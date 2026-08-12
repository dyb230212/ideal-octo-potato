import 'dart:io';
import 'dart:typed_data';

import 'package:epubx/epubx.dart';
import 'package:image/image.dart' as img;
import 'package:kindle_unpack/kindle_unpack.dart';
import 'package:path/path.dart' as p;

import '../../models/models.dart';

class EpubParser {
  /// 解析 EPUB 文件。images 将提取到 [cacheDir] 并重写 HTML 中的 img src。
  static Future<BookContent> parse(String filePath,
      {String? cacheDir}) async {
    final bytes = await File(filePath).readAsBytes();
    return parseBytes(bytes, cacheDir: cacheDir);
  }

  static Future<BookContent> parseBytes(Uint8List bytes,
      {String? cacheDir}) async {
    final book = await EpubReader.readBook(bytes);
    return _fromEpubBook(book, BookFormat.epub, cacheDir: cacheDir);
  }

  /// 解析 MOBI/AZW3 文件：先经 kindle_unpack 转为 EPUB 再走统一流程。
  static Future<BookContent> parseKindle(String filePath,
      {String? cacheDir}) async {
    final bytes = await File(filePath).readAsBytes();
    return parseKindleBytes(bytes, cacheDir: cacheDir);
  }

  static Future<BookContent> parseKindleBytes(Uint8List bytes,
      {String? cacheDir}) async {
    final book = KindleBook.fromBytes(bytes);
    final epubBytes = book.toEpub();
    final epub = await EpubReader.readBook(epubBytes);
    return _fromEpubBook(epub, BookFormat.mobi, cacheDir: cacheDir);
  }

  static Future<BookContent> _fromEpubBook(EpubBook book, BookFormat format,
      {String? cacheDir}) async {
    final chapters = <BookChapter>[];

    void walk(List<EpubChapter>? list) {
      if (list == null) return;
      for (final chapter in list) {
        final title = (chapter.Title ?? '').trim();
        chapters.add(BookChapter(
          title: title.isNotEmpty ? title : 'Untitled',
          html: chapter.HtmlContent ?? '',
        ));
        walk(chapter.SubChapters);
      }
    }

    walk(book.Chapters);

    final images = <String, Uint8List>{};
    final contentImages = book.Content?.Images;
    if (contentImages != null) {
      contentImages.forEach((key, value) {
        final data = value.Content;
        if (data != null) {
          images[key] = data is Uint8List ? data : Uint8List.fromList(data);
        }
      });
    }

    Uint8List? coverBytes;
    final coverImage = book.CoverImage;
    if (coverImage != null) {
      try {
        coverBytes = Uint8List.fromList(img.encodeJpg(coverImage));
      } catch (_) {}
    }

    if (cacheDir != null) {
      await Directory(cacheDir).create(recursive: true);
      if (images.isNotEmpty) {
        final imgDir = Directory(p.join(cacheDir, 'images'));
        await imgDir.create(recursive: true);
        for (var i = 0; i < chapters.length; i++) {
          chapters[i] = BookChapter(
            title: chapters[i].title,
            html: await _rewriteImages(
                chapters[i].html, images, imgDir.path),
          );
        }
      }
      if (coverBytes != null && coverBytes.isNotEmpty) {
        final coverFile = File(p.join(cacheDir, 'cover.jpg'));
        await coverFile.writeAsBytes(coverBytes);
      }
    }

    if (chapters.isEmpty) {
      chapters.add(const BookChapter(title: 'Content', html: '<p></p>'));
    }

    return BookContent(
      title: (book.Title ?? '').trim().isNotEmpty ? book.Title!.trim() : 'Untitled',
      author: book.Author ?? '',
      format: format,
      coverBytes: coverBytes,
      chapters: chapters,
      images: images,
      cacheDir: cacheDir ?? '',
    );
  }

  static Future<String> _rewriteImages(
      String html, Map<String, Uint8List> images, String imgDir) async {
    final imgTag = RegExp(r'<img\b([^>]*)>', caseSensitive: false);
    final imageTag = RegExp(r'<image\b([^>]*)>', caseSensitive: false);
    final replacements = <String, String>{};

    String? attr(String attrs, String name) {
      final m = RegExp(
        '${RegExp.escape(name)}\\s*=\\s*("([^"]*)"|\'([^\']*)\'|[^\\s>]+)',
        caseSensitive: false,
      ).firstMatch(attrs);
      if (m == null) return null;
      return m.group(2) ?? m.group(3) ?? m.group(1);
    }

    void collect(RegExp pattern, String attrName) {
      for (final match in pattern.allMatches(html)) {
        final src = attr(match.group(1)!, attrName);
        if (src == null || src.startsWith('http') || src.startsWith('data:')) {
          continue;
        }
        if (replacements.containsKey(src)) continue;
        var key = src;
        if (!images.containsKey(key)) {
          final base = p.basename(src);
          final matched =
              images.keys.where((k) => p.basename(k) == base).toList();
          if (matched.isEmpty) continue;
          key = matched.first;
        }
        final bytes = images[key]!;
        final ext = p.extension(key).isEmpty ? '.img' : p.extension(key);
        final safeName =
            '${bytes.hashCode.toRadixString(16)}_${p.basenameWithoutExtension(key)}$ext';
        final target = p.join(imgDir, safeName);
        final file = File(target);
        if (!file.existsSync()) {
          file.writeAsBytesSync(bytes);
        }
        replacements[src] = 'local://$target';
      }
    }

    collect(imgTag, 'src');
    collect(imageTag, 'href');
    collect(imageTag, 'xlink:href');
    collect(imageTag, 'src');

    var result = html;
    replacements.forEach((from, to) {
      result = result
          .replaceAll('src="$from"', 'src="$to"')
          .replaceAll("src='$from'", "src='$to'")
          .replaceAll('href="$from"', 'href="$to"')
          .replaceAll("href='$from'", "href='$to'")
          .replaceAll('xlink:href="$from"', 'xlink:href="$to"')
          .replaceAll("xlink:href='$from'", "xlink:href='$to'");
    });
    return result;
  }
}
