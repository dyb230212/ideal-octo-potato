import 'dart:typed_data';

enum BookFormat {
  pdf,
  txt,
  epub,
  mobi,
  azw3;

  static BookFormat fromString(String? s) {
    switch (s?.toLowerCase()) {
      case 'pdf':
        return BookFormat.pdf;
      case 'txt':
        return BookFormat.txt;
      case 'mobi':
        return BookFormat.mobi;
      case 'azw3':
        return BookFormat.azw3;
      case 'epub':
      default:
        return BookFormat.epub;
    }
  }

  static BookFormat? fromExtension(String ext) {
    switch (ext.replaceAll('.', '').toLowerCase()) {
      case 'pdf':
        return BookFormat.pdf;
      case 'txt':
        return BookFormat.txt;
      case 'epub':
        return BookFormat.epub;
      case 'mobi':
        return BookFormat.mobi;
      case 'azw3':
      case 'azw':
        return BookFormat.azw3;
      default:
        return null;
    }
  }
}

class Book {
  final int? id;
  final String title;
  final String author;
  final BookFormat format;
  final String filePath;
  final String? coverPath;
  final int fileSize;
  final int importedAt;
  final bool favorite;

  const Book({
    this.id,
    required this.title,
    required this.author,
    required this.format,
    required this.filePath,
    this.coverPath,
    required this.fileSize,
    required this.importedAt,
    this.favorite = false,
  });

  Book copyWith({
    int? id,
    String? title,
    String? author,
    BookFormat? format,
    String? filePath,
    String? coverPath,
    int? fileSize,
    int? importedAt,
    bool? favorite,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      format: format ?? this.format,
      filePath: filePath ?? this.filePath,
      coverPath: coverPath ?? this.coverPath,
      fileSize: fileSize ?? this.fileSize,
      importedAt: importedAt ?? this.importedAt,
      favorite: favorite ?? this.favorite,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'format': format.name,
      'file_path': filePath,
      'cover_path': coverPath,
      'file_size': fileSize,
      'imported_at': importedAt,
      'favorite': favorite ? 1 : 0,
    };
  }

  factory Book.fromMap(Map<String, Object?> map) {
    return Book(
      id: map['id'] as int?,
      title: map['title'] as String,
      author: (map['author'] as String?) ?? '',
      format: BookFormat.fromString(map['format'] as String?),
      filePath: map['file_path'] as String,
      coverPath: map['cover_path'] as String?,
      fileSize: (map['file_size'] as int?) ?? 0,
      importedAt: (map['imported_at'] as int?) ?? 0,
      favorite: (map['favorite'] as int?) == 1,
    );
  }
}

class ReadingProgress {
  final int bookId;
  final int chapterIndex;
  final double position;
  final int totalSeconds;
  final int lastReadAt;

  const ReadingProgress({
    required this.bookId,
    required this.chapterIndex,
    required this.position,
    required this.totalSeconds,
    required this.lastReadAt,
  });

  Map<String, Object?> toMap() {
    return {
      'book_id': bookId,
      'chapter_index': chapterIndex,
      'position': position,
      'total_seconds': totalSeconds,
      'last_read_at': lastReadAt,
    };
  }

  factory ReadingProgress.fromMap(Map<String, Object?> map) {
    return ReadingProgress(
      bookId: map['book_id'] as int,
      chapterIndex: (map['chapter_index'] as int?) ?? 0,
      position: ((map['position'] as num?) ?? 0).toDouble(),
      totalSeconds: (map['total_seconds'] as int?) ?? 0,
      lastReadAt: (map['last_read_at'] as int?) ?? 0,
    );
  }
}

class Bookmark {
  final int id;
  final int bookId;
  final int chapterIndex;
  final double position;
  final String text;
  final int createdAt;

  const Bookmark({
    this.id = 0,
    required this.bookId,
    required this.chapterIndex,
    required this.position,
    required this.text,
    required this.createdAt,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'book_id': bookId,
      'chapter_index': chapterIndex,
      'position': position,
      'text': text,
      'created_at': createdAt,
    };
  }

  factory Bookmark.fromMap(Map<String, Object?> map) {
    return Bookmark(
      id: (map['id'] as int?) ?? 0,
      bookId: map['book_id'] as int,
      chapterIndex: (map['chapter_index'] as int?) ?? 0,
      position: ((map['position'] as num?) ?? 0).toDouble(),
      text: (map['text'] as String?) ?? '',
      createdAt: (map['created_at'] as int?) ?? 0,
    );
  }
}

class BookChapter {
  final String title;
  final String html;
  final String id;

  const BookChapter({
    required this.title,
    required this.html,
    this.id = '',
  });
}

enum ContentBlockType { title, heading, paragraph, quote, image, spacer }

/// 分页渲染的一个内容块：文本或图片。
class ContentBlock {
  final ContentBlockType type;
  final String text;
  final String? imagePath;
  final double? imageAspect;
  final int headingLevel;

  const ContentBlock({
    required this.type,
    this.text = '',
    this.imagePath,
    this.imageAspect,
    this.headingLevel = 0,
  });

  ContentBlock copyWith({String? text}) => ContentBlock(
        type: type,
        text: text ?? this.text,
        imagePath: imagePath,
        imageAspect: imageAspect,
        headingLevel: headingLevel,
      );
}

/// 一"页"的内容：属于某个章节的若干块，总高度不超过一屏。
class BookPage {
  final int chapterIndex;
  final List<ContentBlock> blocks;

  const BookPage({required this.chapterIndex, required this.blocks});
}

/// 全书分页结果。
class PaginationResult {
  final List<BookPage> pages;
  final List<int> chapterStartPage;

  const PaginationResult({required this.pages, required this.chapterStartPage});
}

class BookContent {
  final String title;
  final String author;
  final BookFormat format;
  final Uint8List? coverBytes;
  final List<BookChapter> chapters;
  final Map<String, Uint8List> images;
  final String cacheDir;

  const BookContent({
    required this.title,
    this.author = '',
    required this.format,
    this.coverBytes,
    required this.chapters,
    this.images = const {},
    this.cacheDir = '',
  });

  String get plainText {
    final buffer = StringBuffer();
    for (final chapter in chapters) {
      buffer.writeln(chapter.title);
      buffer.writeln(stripHtml(chapter.html));
      buffer.writeln();
    }
    return buffer.toString();
  }

  static String stripHtml(String html) {
    final regex = RegExp(r'<[^>]*>');
    return html.replaceAll(regex, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

class BookWithMeta {
  final Book book;
  final ReadingProgress? progress;
  final int bookmarkCount;

  const BookWithMeta({
    required this.book,
    this.progress,
    this.bookmarkCount = 0,
  });

  double get percent {
    if (progress == null) return 0;
    return (progress!.position).clamp(0.0, 1.0);
  }
}
