import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:light_reader/models/models.dart';
import 'package:light_reader/services/pagination/paginator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BookChapter chapter(String title, String text) => BookChapter(
        title: title,
        html: '<p>${text.replaceAll('\n', '</p><p>')}</p>',
      );

  String longText(int chars) => List.filled(chars, '字').join();

  const layout = PageLayout(
    width: 300,
    height: 400,
    fontSize: 16,
    lineHeight: 1.5,
    letterSpacing: 0.2,
  );

  test('paginates long chapters into multiple pages', () async {
    final chapters = [
      chapter('第一章', longText(3000)),
      chapter('第二章', longText(500)),
      chapter('第三章', longText(2000)),
    ];
    final result = await paginateBook(chapters, layout);

    expect(result.pages, isNotEmpty);
    expect(result.chapterStartPage.length, chapters.length);
    expect(result.pages.length, greaterThan(chapters.length));
    expect(result.chapterStartPage.first, 0);
    expect(result.chapterStartPage[1], greaterThan(0));
    expect(result.pages.last.chapterIndex, 2);
  });

  test('chapterStartPage maps each chapter start', () async {
    final chapters = [
      chapter('一', longText(1500)),
      chapter('二', longText(1500)),
      chapter('三', longText(1500)),
    ];
    final result = await paginateBook(chapters, layout);
    final starts = result.chapterStartPage;

    expect(starts, hasLength(3));
    for (var ci = 0; ci < starts.length; ci++) {
      final page = result.pages[starts[ci]];
      expect(page.chapterIndex, ci);
    }
  });

  test('every page block text fits within page height', () async {
    final chapters = [chapter('全', longText(5000))];
    final result = await paginateBook(chapters, layout);

    for (final page in result.pages) {
      for (final block in page.blocks) {
        if (block.type == ContentBlockType.paragraph) {
          final tp = TextPainterTest.measure(block.text, layout);
          expect(tp, lessThanOrEqualTo(layout.height + 1));
        }
      }
    }
  });

  test('image blocks keep their position among text', () async {
    final chapters = [
      BookChapter(
        title: '图文',
        html:
            '<p>第一段文字</p><img src="local:///tmp/x.jpg" width="100" height="50"/><p>第二段文字</p>',
      ),
    ];
    final result = await paginateBook(chapters, layout);

    final blocks = result.pages.first.blocks;
    final imageBlock = blocks.where((b) => b.type == ContentBlockType.image);
    expect(imageBlock, hasLength(1));
    expect(blocks.indexOf(imageBlock.first), greaterThan(0));
  });

  test('SVG image tag parsed as image block', () async {
    final chapters = [
      BookChapter(
        title: 'svg图',
        html:
            '<p>图前</p><svg><image xlink:href="local:///tmp/sv.png" width="100" height="50"/></svg><p>图后</p>',
      ),
    ];
    final result = await paginateBook(chapters, layout);

    final blocks = result.pages.first.blocks;
    final imageBlock = blocks.where((b) => b.type == ContentBlockType.image);
    expect(imageBlock, hasLength(1));
    expect(imageBlock.first.text, 'local:///tmp/sv.png');
  });

  test('uppercase IMG with src after other attrs parsed', () async {
    final chapters = [
      BookChapter(
        title: '大写',
        html:
            '<p>前</p><IMG width="100" src="local:///tmp/up.png" height="50"><p>后</p>',
      ),
    ];
    final result = await paginateBook(chapters, layout);

    final blocks = result.pages.first.blocks;
    final imageBlock = blocks.where((b) => b.type == ContentBlockType.image);
    expect(imageBlock, hasLength(1));
    expect(imageBlock.first.imagePath, '/tmp/up.png');
  });

  test('streaming pagination batches cover all chapters', () async {
    final chapters = [
      chapter('一', longText(1500)),
      chapter('二', longText(1500)),
      chapter('三', longText(1500)),
    ];
    final allPages = <BookPage>[];
    final chapterStart = <int>[];
    var next = 0;
    var done = false;
    while (!done) {
      final batch = await paginateBatch(
        chapters,
        layout,
        startChapter: next,
        chapterStartOffset: allPages.length,
        batchSize: 1,
      );
      allPages.addAll(batch.pages);
      chapterStart.addAll(batch.chapterStartPage);
      next = batch.nextChapter;
      done = batch.done;
    }

    expect(chapterStart.length, 3);
    expect(allPages.last.chapterIndex, 2);
    expect(chapterStart.first, 0);
    for (var ci = 0; ci < chapterStart.length; ci++) {
      expect(allPages[chapterStart[ci]].chapterIndex, ci);
    }
  });
}

class TextPainterTest {
  static double measure(String text, PageLayout layout) {
    final style = layout.styleFor(const ContentBlock(
        type: ContentBlockType.paragraph, text: ''));
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: layout.width);
    return tp.height;
  }
}
