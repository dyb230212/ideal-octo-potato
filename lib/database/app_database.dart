import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'light_reader.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE books (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            author TEXT,
            format TEXT NOT NULL,
            file_path TEXT NOT NULL,
            cover_path TEXT,
            file_size INTEGER NOT NULL DEFAULT 0,
            imported_at INTEGER NOT NULL,
            favorite INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE reading_progress (
            book_id INTEGER PRIMARY KEY,
            chapter_index INTEGER NOT NULL DEFAULT 0,
            position REAL NOT NULL DEFAULT 0,
            total_seconds INTEGER NOT NULL DEFAULT 0,
            last_read_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE bookmarks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER NOT NULL,
            chapter_index INTEGER NOT NULL,
            position REAL NOT NULL,
            text TEXT,
            created_at INTEGER NOT NULL
          )
        ''');
        await db.execute(
            'CREATE INDEX idx_bookmarks_book ON bookmarks(book_id)');
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  // ---------- Books ----------

  Future<int> insertBook(Book book) async {
    final db = await database;
    return db.insert('books', book.toMap()..remove('id'));
  }

  Future<List<Book>> getAllBooks() async {
    final db = await database;
    final rows = await db.query('books', orderBy: 'imported_at DESC');
    return rows.map(Book.fromMap).toList();
  }

  Future<Book?> getBook(int id) async {
    final db = await database;
    final rows = await db.query('books', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Book.fromMap(rows.first);
  }

  Future<Book?> getBookByPath(String filePath) async {
    final db = await database;
    final rows =
        await db.query('books', where: 'file_path = ?', whereArgs: [filePath]);
    if (rows.isEmpty) return null;
    return Book.fromMap(rows.first);
  }

  Future<Book?> getBookByTitleAndSize(String title, int fileSize) async {
    final db = await database;
    final rows = await db.query('books',
        where: 'title = ? AND file_size = ?', whereArgs: [title, fileSize]);
    if (rows.isEmpty) return null;
    return Book.fromMap(rows.first);
  }

  Future<int> updateBook(Book book) async {
    final db = await database;
    return db.update('books', book.toMap()..remove('id'),
        where: 'id = ?', whereArgs: [book.id]);
  }

  Future<void> setFavorite(int bookId, bool favorite) async {
    final db = await database;
    await db.update('books', {'favorite': favorite ? 1 : 0},
        where: 'id = ?', whereArgs: [bookId]);
  }

  Future<void> deleteBook(int id) async {
    final db = await database;
    await db.delete('books', where: 'id = ?', whereArgs: [id]);
    await db.delete('reading_progress', where: 'book_id = ?', whereArgs: [id]);
    await db.delete('bookmarks', where: 'book_id = ?', whereArgs: [id]);
  }

  // ---------- Reading progress ----------

  Future<ReadingProgress?> getProgress(int bookId) async {
    final db = await database;
    final rows = await db.query('reading_progress',
        where: 'book_id = ?', whereArgs: [bookId]);
    if (rows.isEmpty) return null;
    return ReadingProgress.fromMap(rows.first);
  }

  Future<void> saveProgress(ReadingProgress progress) async {
    final db = await database;
    await db.insert(
      'reading_progress',
      progress.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> addReadingSeconds(int bookId, int seconds) async {
    final existing = await getProgress(bookId);
    final total = (existing?.totalSeconds ?? 0) + seconds;
    await saveProgress(ReadingProgress(
      bookId: bookId,
      chapterIndex: existing?.chapterIndex ?? 0,
      position: existing?.position ?? 0,
      totalSeconds: total,
      lastReadAt: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  // ---------- Bookmarks ----------

  Future<List<Bookmark>> getBookmarks(int bookId) async {
    final db = await database;
    final rows = await db.query('bookmarks',
        where: 'book_id = ?', whereArgs: [bookId], orderBy: 'created_at DESC');
    return rows.map(Bookmark.fromMap).toList();
  }

  Future<int> countBookmarks(int bookId) async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM bookmarks WHERE book_id = ?', [bookId]);
    return Sqflite.firstIntValue(result) ?? 0;
  }  Future<int> insertBookmark(Bookmark bookmark) async {
    final db = await database;
    return db.insert('bookmarks', bookmark.toMap()..remove('id'));
  }

  Future<void> deleteBookmark(int id) async {
    final db = await database;
    await db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteBookmarksForBook(int bookId) async {
    final db = await database;
    await db.delete('bookmarks', where: 'book_id = ?', whereArgs: [bookId]);
  }
}
