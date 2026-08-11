import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:pdfx/pdfx.dart';

import '../../models/models.dart';

class PdfParser {
  static Future<BookContent> parse(String filePath) async {
    final doc = await PdfDocument.openFile(filePath);
    Uint8List? coverBytes;
    try {
      if (doc.pagesCount > 0) {
        final page = await doc.getPage(1);
        try {
          final img = await page.render(
            width: page.width,
            height: page.height,
            format: PdfPageImageFormat.jpeg,
            backgroundColor: '#FFFFFF',
          );
          if (img != null) {
            coverBytes = img.bytes;
          }
        } finally {
          await page.close();
        }
      }
    } finally {
      await doc.close();
    }
    final title = p.basenameWithoutExtension(filePath);
    return BookContent(
      title: title,
      author: '',
      format: BookFormat.pdf,
      coverBytes: coverBytes,
      chapters: const [],
    );
  }

  static Future<BookContent> parseBytes(Uint8List bytes) async {
    final doc = await PdfDocument.openData(bytes);
    Uint8List? coverBytes;
    try {
      if (doc.pagesCount > 0) {
        final page = await doc.getPage(1);
        try {
          final img = await page.render(
            width: page.width,
            height: page.height,
            format: PdfPageImageFormat.jpeg,
            backgroundColor: '#FFFFFF',
          );
          if (img != null) {
            coverBytes = img.bytes;
          }
        } finally {
          await page.close();
        }
      }
    } finally {
      await doc.close();
    }
    return BookContent(
      title: 'Untitled',
      author: '',
      format: BookFormat.pdf,
      coverBytes: coverBytes,
      chapters: const [],
    );
  }
}
