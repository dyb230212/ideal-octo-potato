import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../models/models.dart';
import 'epub_parser.dart';
import 'pdf_parser.dart';
import 'txt_parser.dart';

class BookParser {
  static Future<BookContent> parse(String filePath) async {
    final format = BookFormat.fromExtension(p.extension(filePath));
    if (format == null) {
      throw Exception('Unsupported format: $filePath');
    }
    switch (format) {
      case BookFormat.pdf:
        return PdfParser.parse(filePath);
      case BookFormat.txt:
        return TxtParser.parse(filePath);
      case BookFormat.epub:
        return EpubParser.parse(filePath);
      case BookFormat.mobi:
      case BookFormat.azw3:
        return EpubParser.parseKindle(filePath);
    }
  }

  /// 统一解析入口：以文件名识别格式，文本类格式可传入缓存目录用于提取图片。
  static Future<BookContent> parseBytesFor(
      String fileName, Uint8List bytes,
      {String? cacheDir}) {
    final format = BookFormat.fromExtension(p.extension(fileName));
    if (format == null) {
      throw Exception('Unsupported format: $fileName');
    }
    switch (format) {
      case BookFormat.pdf:
        return PdfParser.parseBytes(bytes);
      case BookFormat.txt:
        return TxtParser.parseBytes(bytes);
      case BookFormat.epub:
        return EpubParser.parseBytes(bytes, cacheDir: cacheDir);
      case BookFormat.mobi:
      case BookFormat.azw3:
        return EpubParser.parseKindleBytes(bytes, cacheDir: cacheDir);
    }
  }
}
