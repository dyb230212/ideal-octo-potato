import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:light_reader/services/parsers/book_parser.dart';

void main() {
  test('TXT UTF-8 parse', () async {
    final content = await BookParser.parse('test/fixtures/sample_utf8.txt');
    expect(content.chapters, isNotEmpty);
    expect(content.plainText, contains('测试书籍'));
  });

  test('TXT GBK parse', () async {
    final content = await BookParser.parse('test/fixtures/sample_gbk.txt');
    expect(content.chapters, isNotEmpty);
    expect(content.plainText, contains('测试书籍'));
  });

  test('EPUB with image & cover parse', () async {
    final content = await BookParser.parse('test/fixtures/sample.epub');
    expect(content.chapters, isNotEmpty);
    expect(content.title, contains('测试'));
    expect(content.images, isNotEmpty);
    expect(content.coverBytes, isNotNull);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('MOBI parse via kindle_unpack', () async {
    final bytes = File('test/fixtures/sample.mobi').readAsBytesSync();
    final content =
        await BookParser.parseBytesFor('sample.mobi', bytes);
    expect(content.chapters, isNotEmpty);
    expect(content.plainText.trim(), isNotEmpty);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('EPUB with cacheDir image rewrite', () async {
    final dir = Directory.systemTemp.createTempSync('epub_test');
    final bytes = File('test/fixtures/sample.epub').readAsBytesSync();
    final content = await BookParser.parseBytesFor('sample.epub', bytes,
        cacheDir: dir.path);
    expect(content.chapters, isNotEmpty);
    expect(content.chapters.first.html, contains('local://'));
    final imgDir = Directory(dir.path + '/images');
    expect(imgDir.existsSync(), isTrue);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('EPUB without image parse', () async {
    final content = await BookParser.parse('test/fixtures/sample_noimg.epub');
    expect(content.chapters, isNotEmpty);
    expect(content.title, contains('测试'));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
