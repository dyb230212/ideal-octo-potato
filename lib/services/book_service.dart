import 'dart:io';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import '../models/models.dart';
import 'parsers/book_parser.dart';
import 'permission_service.dart';

class BookService {
  BookService._();

  static final BookService instance = BookService._();

  final Map<int, BookContent> _contentCache = {};
  final Set<int> _parsing = {};

  static const supportedExtensions = [
    'pdf',
    'txt',
    'epub',
    'mobi',
    'azw3',
    'azw',
  ];

  Future<Directory> get _booksDir async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'books'));
    await dir.create(recursive: true);
    return dir;
  }

  Future<Directory> _coverDirFor(int bookId) async {
    final cache = await getApplicationCacheDirectory();
    final dir = Directory(p.join(cache.path, 'covers', '$bookId'));
    await dir.create(recursive: true);
    return dir;
  }

  Future<Directory> _epubCacheDirFor(int bookId) async {
    final cache = await getApplicationCacheDirectory();
    final dir = Directory(p.join(cache.path, 'epub', '$bookId'));
    await dir.create(recursive: true);
    return dir;
  }

  // ---------- 手动选择文件导入 ----------

  Future<List<Book>> importFromPicker() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: supportedExtensions,
      allowMultiple: true,
    );
    if (result == null) return const [];
    final books = <Book>[];
    for (final file in result.files) {
      if (file.path != null) {
        final book = await importFile(file.path!);
        if (book != null) books.add(book);
      }
    }
    return books;
  }

  Future<Book?> importFile(String srcPath) async {
    final ext = p.extension(srcPath).toLowerCase().replaceFirst('.', '');
    if (!supportedExtensions.contains(ext)) return null;

    final fileName = p.basename(srcPath);
    final title = p.basenameWithoutExtension(fileName);
    final srcSize = await _safeFileSize(srcPath);

    final byPath = await AppDatabase.instance.getBookByPath(srcPath);
    if (byPath != null) return byPath;
    final byDup =
        await AppDatabase.instance.getBookByTitleAndSize(title, srcSize);
    if (byDup != null) return byDup;

    final destDir = await _booksDir;
    final uniqueName =
        '${DateTime.now().millisecondsSinceEpoch}_${fileName.replaceAll(' ', '_')}';
    final destPath = p.join(destDir.path, uniqueName);

    var copied = false;
    try {
      await File(srcPath).copy(destPath);
      copied = true;
    } catch (e) {
      // SAF 临时路径可能已失效，尝试直接复制失败时记录但继续
      debugPrint('copy failed: $e');
    }

    final size = copied ? await _safeFileSize(destPath) : srcSize;
    final book = Book(
      title: title,
      author: '',
      format: BookFormat.fromExtension(ext) ?? BookFormat.epub,
      filePath: copied ? destPath : srcPath,
      coverPath: null,
      fileSize: size,
      importedAt: DateTime.now().millisecondsSinceEpoch,
    );
    return AppDatabase.instance.insertBook(book).then((id) => book.copyWith(id: id));
  }

  Future<int> _safeFileSize(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) return await f.length();
    } catch (_) {}
    return 0;
  }

  // ---------- 扫描本地书籍 ----------

  /// 扫描常见公共目录中的书籍文件。
  Future<int> scanLocal() async {
    if (Platform.isAndroid && !await PermissionService.requestStoragePermission()) {
      return 0;
    }
    var count = 0;
    for (final root in _scanRoots()) {
      count += await _scanDir(FileSystemEntity.isDirectorySync(root) ? Directory(root) : null, depth: 0);
    }
    return count;
  }

  /// 用户手动选择目录后扫描（SAF，无需存储权限）。
  Future<int> scanFromDirectoryPicker() async {
    final dirPath = await FilePicker.platform.getDirectoryPath();
    if (dirPath == null) return 0;
    final dir = Directory(dirPath);
    if (!await dir.exists()) return 0;
    return _scanDir(dir, depth: 0);
  }

  List<String> _scanRoots() {
    final roots = <String>[];
    final base = '/storage/emulated/0';
    const subDirs = ['Download', 'Documents', 'Books', 'eBooks', 'Kindle'];
    roots.add(base);
    for (final sub in subDirs) {
      roots.add('$base/$sub');
    }
    return roots;
  }

  Future<int> _scanDir(Directory? dir, {required int depth}) async {
    if (dir == null || depth > 4) return 0;
    var count = 0;
    try {
      await for (final entity in dir.list(followLinks: false)) {
        try {
          if (entity is Directory) {
            final name = p.basename(entity.path);
            if (name.startsWith('.') || name == 'Android' || name == 'obb') {
              continue;
            }
            if (name == 'books' && entity.path.contains('documents')) {
              continue;
            }
            count += await _scanDir(entity, depth: depth + 1);
          } else if (entity is File) {
            final ext = p.extension(entity.path).toLowerCase().replaceFirst('.', '');
            if (supportedExtensions.contains(ext)) {
              final book = await importFile(entity.path);
              if (book != null) count++;
            }
          }
        } catch (_) {}
      }
    } catch (_) {}
    return count;
  }

  // ---------- 内容解析（惰性） ----------

  /// 获取书籍解析内容，带内存缓存；首次解析后更新元数据与封面。
  Future<BookContent> getContent(Book book) async {
    final id = book.id!;
    final cached = _contentCache[id];
    if (cached != null) return cached;

    if (_parsing.contains(id)) {
      await Future.delayed(const Duration(milliseconds: 200));
      return getContent(book);
    }

    _parsing.add(id);
    try {
      final bytes = await File(book.filePath).readAsBytes();
      final isRich = book.format == BookFormat.epub ||
          book.format == BookFormat.mobi ||
          book.format == BookFormat.azw3;
      final cacheDir = isRich ? (await _epubCacheDirFor(id)).path : null;
      final fileName = p.basename(book.filePath);
      final parseArgs = (fileName, bytes, cacheDir);
      var content = await Isolate.run(
          () => BookParser.parseBytesFor(parseArgs.$1, parseArgs.$2,
              cacheDir: parseArgs.$3));
      if (content.cacheDir.isEmpty && cacheDir != null) {
        content = BookContent(
          title: content.title,
          author: content.author,
          format: content.format,
          coverBytes: content.coverBytes,
          chapters: content.chapters,
          images: content.images,
          cacheDir: cacheDir,
        );
      }
      _contentCache[id] = content;
      await _updateMeta(book, content);
      return content;
    } finally {
      _parsing.remove(id);
    }
  }

  Future<void> _updateMeta(Book book, BookContent content) async {
    String? coverPath;
    if (content.coverBytes != null && content.coverBytes!.isNotEmpty) {
      try {
        final dir = await _coverDirFor(book.id!);
        final ext = book.format == BookFormat.epub || book.format == BookFormat.mobi || book.format == BookFormat.azw3
            ? '.jpg'
            : '.jpg';
        final file = File(p.join(dir.path, 'cover$ext'));
        if (!await file.exists()) {
          await file.writeAsBytes(content.coverBytes!);
        }
        coverPath = file.path;
      } catch (_) {}
    }
    final title = content.title.trim().isNotEmpty ? content.title : book.title;
    final updated = book.copyWith(
      title: title,
      author: content.author,
      coverPath: coverPath ?? book.coverPath,
    );
    await AppDatabase.instance.updateBook(updated);
  }

  void clearCache(int bookId) {
    _contentCache.remove(bookId);
  }

  // ---------- 封面 ----------

  Future<String?> resolveCoverPath(Book book) async {
    if (book.coverPath != null && await File(book.coverPath!).exists()) {
      return book.coverPath;
    }
    return null;
  }

  Future<Uint8List?> getCoverBytes(Book book) async {
    final path = await resolveCoverPath(book);
    if (path != null) {
      try {
        return await File(path).readAsBytes();
      } catch (_) {}
    }
    try {
      final content = await getContent(book);
      return content.coverBytes;
    } catch (_) {
      return null;
    }
  }

  // ---------- 删除 ----------

  Future<void> deleteBook(Book book) async {
    _contentCache.remove(book.id);
    try {
      final file = File(book.filePath);
      if (await file.exists()) await file.delete();
    } catch (_) {}
    try {
      final cache = await getApplicationCacheDirectory();
      for (final sub in ['covers/${book.id}', 'epub/${book.id}']) {
        final dir = Directory(p.join(cache.path, sub));
        if (await dir.exists()) {
          await dir.delete(recursive: true);
        }
      }
    } catch (_) {}
    await AppDatabase.instance.deleteBook(book.id!);
  }

  // ---------- 搜索 ----------

  Future<List<SearchHit>> search(Book book, String query) async {
    final content = await getContent(book);
    final hits = <SearchHit>[];
    if (query.trim().isEmpty) return hits;
    final q = query.toLowerCase();
    for (var i = 0; i < content.chapters.length; i++) {
      final chapter = content.chapters[i];
      final plain = BookContent.stripHtml(chapter.html);
      final lower = plain.toLowerCase();
      var idx = lower.indexOf(q);
      while (idx != -1 && hits.length < 500) {
        final start = idx - 20 < 0 ? 0 : idx - 20;
        final end = idx + q.length + 40 > plain.length ? plain.length : idx + q.length + 40;
        final snippet = plain.substring(start, end).trim();
        hits.add(SearchHit(
          chapterIndex: i,
          chapterTitle: chapter.title,
          snippet: snippet,
          matchIndex: idx,
        ));
        idx = lower.indexOf(q, idx + q.length);
      }
    }
    return hits;
  }
}

class SearchHit {
  final int chapterIndex;
  final String chapterTitle;
  final String snippet;
  final int matchIndex;

  const SearchHit({
    required this.chapterIndex,
    required this.chapterTitle,
    required this.snippet,
    required this.matchIndex,
  });
}
