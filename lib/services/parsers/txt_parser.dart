import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fast_gbk/fast_gbk.dart';

import '../../models/models.dart';

class TxtParser {
  static Future<BookContent> parse(String filePath) async {
    final bytes = await File(filePath).readAsBytes();
    return parseBytes(bytes);
  }

  static Future<BookContent> parseBytes(Uint8List bytes) async {
    final text = _decode(bytes);
    final title = _extractTitle(text);
    final chapters = _splitChapters(text, title);
    return BookContent(
      title: title,
      author: '',
      format: BookFormat.txt,
      chapters: chapters,
    );
  }

  static String _decode(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return utf8.decode(bytes.sublist(3));
    }
    if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
      return _decodeUtf16(bytes, 2);
    }
    if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
      return _decodeUtf16(bytes, 0);
    }
    try {
      return utf8.decode(bytes);
    } catch (_) {
      // 非 UTF-8，尝试常见中文编码 GBK/GB2312
    }
    try {
      return const GbkDecoder(allowMalformed: true).convert(bytes);
    } catch (_) {
      // 最后兜底：宽松 UTF-8
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  static String _decodeUtf16(Uint8List bytes, int offset) {
    try {
      if (offset == 2) {
        return String.fromCharCodes(
            bytes.sublist(2).buffer.asUint16List().map((e) => e));
      }
      return String.fromCharCodes(
          bytes.sublist(2).buffer.asUint16List().map(_swapEndian));
    } catch (_) {}
    return utf8.decode(bytes, allowMalformed: true);
  }

  static int _swapEndian(int v) =>
      ((v & 0xFF) << 8) | ((v >> 8) & 0xFF);

  static String _extractTitle(String text) {
    final lines = text.split(RegExp(r'\r?\n')).map((e) => e.trim()).toList();
    for (final line in lines.take(20)) {
      if (line.isNotEmpty && line.length < 40) return line;
    }
    return '未命名';
  }

  static List<BookChapter> _splitChapters(String text, String title) {
    final normalized = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final paragraphs = normalized
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final chapterRegex = RegExp(
        r'^\s*(第[零〇一二三四五六七八九十百千万两0-9０-９]{1,8}[章节卷回部集篇幕].*'
        r'|(([0-9０-９]{1,4}|[一二三四五六七八九十]{1,4})[、.．]\s*\S)'
        r'|(Chapter|CHAPTER|CHAP|Part|Section|Book|Volume)\s+([0-9]{1,4}|[IVXLCivxlc]{1,6}|[A-Za-z]+).*'
        r'|(序章|序言|序|楔子|引子|前言|卷首|引|后记|尾声|终章|完结感言|番外|外传|附?录))'
        r'\s*$');

    final chapters = <BookChapter>[];
    var currentTitle = title;
    final buffer = StringBuffer();

    void flush() {
      final content = buffer.toString().trim();
      if (content.isNotEmpty) {
        chapters.add(BookChapter(
          title: currentTitle,
          html: _paragraphsToHtml(content),
        ));
        buffer.clear();
      }
    }

    for (final para in paragraphs) {
      if (chapterRegex.hasMatch(para)) {
        flush();
        currentTitle = para;
      } else {
        buffer.writeln(para);
      }
    }
    flush();

    if (chapters.length <= 1 && paragraphs.length > 80) {
      final all = chapters.isEmpty
          ? paragraphs
          : paragraphs.skip(paragraphs.indexOf(paragraphs.first)).toList();
      chapters.clear();
      for (var i = 0; i < all.length; i += 50) {
        final chunk =
            all.sublist(i, i + 50 > all.length ? all.length : i + 50);
        chapters.add(BookChapter(
          title: '第${i ~/ 50 + 1}节',
          html: _paragraphsToHtml(chunk.join('\n')),
        ));
      }
    }

    if (chapters.isEmpty && paragraphs.isNotEmpty) {
      chapters.add(BookChapter(
        title: title,
        html: _paragraphsToHtml(paragraphs.join('\n')),
      ));
    }
    return chapters;
  }

  static String _paragraphsToHtml(String text) {
    final paragraphs = text.split('\n').where((e) => e.isNotEmpty);
    final buffer = StringBuffer();
    for (final para in paragraphs) {
      final escaped = _escapeHtml(para);
      buffer.writeln('<p>$escaped</p>');
    }
    return buffer.toString();
  }

  static String _escapeHtml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');
  }
}
