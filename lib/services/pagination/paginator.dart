import 'package:flutter/painting.dart';

import '../../models/models.dart';
import 'html_blocks.dart';

/// 分页布局参数（分页与渲染共用，保证一致）。
class PageLayout {
  final double width;
  final double height;
  final double fontSize;
  final double lineHeight;
  final double letterSpacing;
  final String fontFamily;
  final double paragraphGap;
  final double maxImageHeight;
  final String imageCacheDir;

  const PageLayout({
    required this.width,
    required this.height,
    required this.fontSize,
    required this.lineHeight,
    required this.letterSpacing,
    this.fontFamily = 'system',
    this.paragraphGap = 10,
    this.maxImageHeight = 240,
    this.imageCacheDir = '',
  });

  TextStyle styleFor(ContentBlock b) {
    double size = fontSize;
    FontWeight weight = FontWeight.normal;
    FontStyle fontStyle = FontStyle.normal;
    switch (b.type) {
      case ContentBlockType.title:
        size = fontSize + 6;
        weight = FontWeight.w700;
      case ContentBlockType.heading:
        size = fontSize + 3;
        weight = FontWeight.w600;
      case ContentBlockType.quote:
        fontStyle = FontStyle.italic;
      case ContentBlockType.paragraph:
      case ContentBlockType.image:
      case ContentBlockType.spacer:
        break;
    }
    return TextStyle(
      fontSize: size,
      height: lineHeight,
      letterSpacing: letterSpacing,
      fontWeight: weight,
      fontStyle: fontStyle,
      fontFamily: fontFamily == 'system' ? null : fontFamily,
    );
  }

  double heightForImage(double? aspect) {
    final w = aspect ?? 1.0;
    if (w <= 0) return maxImageHeight;
    final h = width / w;
    return h > maxImageHeight ? maxImageHeight : h;
  }
}

/// 全书分页：解析 blocks + TextPainter 分页。
///
/// TextPainter 的 native 排版引擎仅在主 isolate 可用，无法在 `Isolate.run`
/// 中执行；这里改为逐章处理，每章让出一次事件循环，避免长时间阻塞 UI。
Future<PaginationResult> paginateBook(
  List<BookChapter> chapters,
  PageLayout layout, {
  void Function(int done, int total)? onProgress,
}) async {
  final allPages = <BookPage>[];
  final chapterStart = <int>[];
  var start = 0;
  while (start < chapters.length) {
    final batch = await paginateBatch(
      chapters,
      layout,
      startChapter: start,
      chapterStartOffset: allPages.length,
    );
    allPages.addAll(batch.pages);
    chapterStart.addAll(batch.chapterStartPage);
    start = batch.nextChapter;
    onProgress?.call(start, chapters.length);
    await Future<void>.delayed(Duration.zero);
  }
  if (allPages.isEmpty) {
    allPages.add(
      BookPage(
        chapterIndex: 0,
        blocks: const [
          ContentBlock(type: ContentBlockType.paragraph, text: ''),
        ],
      ),
    );
    chapterStart.add(0);
  }
  return PaginationResult(pages: allPages, chapterStartPage: chapterStart);
}

/// 单批分页结果。用于流式分页：调用方逐批处理并合并，首屏可提前渲染。
class PaginationBatch {
  /// 本批新增页面。
  final List<BookPage> pages;

  /// 本批章节的起始页索引（全书累计）。
  final List<int> chapterStartPage;

  /// 下一批起始章节索引。
  final int nextChapter;

  /// 是否已处理完全部章节。
  final bool done;

  const PaginationBatch({
    required this.pages,
    required this.chapterStartPage,
    required this.nextChapter,
    required this.done,
  });
}

/// 从 [startChapter] 开始分页 [batchSize] 章。HTML→blocks 解析与 TextPainter
/// 测量均逐章处理，每章让出一次事件循环；调用方据此实现流式/增量分页。
Future<PaginationBatch> paginateBatch(
  List<BookChapter> chapters,
  PageLayout layout, {
  required int startChapter,
  required int chapterStartOffset,
  int batchSize = 2,
}) async {
  final parser = HtmlBlockParser(cacheDir: layout.imageCacheDir);
  final pages = <BookPage>[];
  final chapterStart = <int>[];
  final end = (startChapter + batchSize).clamp(0, chapters.length);
  for (var ci = startChapter; ci < end; ci++) {
    chapterStart.add(chapterStartOffset + pages.length);
    final blocks = parser.parse(chapters[ci].html);
    pages.addAll(await _paginateChapter(ci, blocks, layout));
  }
  if (end >= chapters.length && pages.isEmpty) {
    pages.add(
      BookPage(
        chapterIndex: 0,
        blocks: const [
          ContentBlock(type: ContentBlockType.paragraph, text: ''),
        ],
      ),
    );
    chapterStart.add(chapterStartOffset);
  }
  return PaginationBatch(
    pages: pages,
    chapterStartPage: chapterStart,
    nextChapter: end,
    done: end >= chapters.length,
  );
}

/// 分页一章，每产生一页让出一次事件循环，保证大章节不长时间阻塞 UI。
Future<List<BookPage>> _paginateChapter(
  int chapterIndex,
  List<ContentBlock> blocks,
  PageLayout layout,
) async {
  final pages = <BookPage>[];
  var current = <ContentBlock>[];
  var used = 0.0;

  void flush() {
    if (current.isNotEmpty) {
      pages.add(BookPage(chapterIndex: chapterIndex, blocks: List.of(current)));
      current = [];
    }
    used = 0;
  }

  for (var block in blocks) {
    if (block.type == ContentBlockType.image) {
      final h = layout.heightForImage(block.imageAspect);
      if (used + h > layout.height && current.isNotEmpty) flush();
      if (h > layout.height) {
        // 单图超过整页，仍占一页。
        flush();
      }
      current.add(block);
      used += h + layout.paragraphGap;
      await Future<void>.delayed(Duration.zero);
      continue;
    }

    final text = block.text;
    if (text.isEmpty) continue;
    final style = layout.styleFor(block);
    var rest = text;
    while (rest.isNotEmpty) {
      final avail = layout.height - used;
      final fitLen = _measureFit(rest, style, layout.width, avail);
      if (fitLen <= 0) {
        if (current.isNotEmpty) flush();
        break;
      }
      final fitted = rest.substring(0, fitLen);
      current.add(block.copyWith(text: fitted));
      used += _measureHeight(fitted, style, layout.width) + layout.paragraphGap;
      rest = rest.substring(fitLen);
      if (rest.isNotEmpty) flush();
      await Future<void>.delayed(Duration.zero);
    }
  }
  flush();
  return pages;
}

TextPainter _painter(String text, TextStyle style, double width) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: width);
  return tp;
}

double _measureHeight(String text, TextStyle style, double width) {
  if (text.isEmpty) return 0;
  return _painter(text, style, width).height;
}

/// 返回 [text] 在高度 [height] 内能容纳的最大字符数。
///
/// 先用全文 layout 一次，通过 [getPositionForOffset] 精确定位高度边界处的
/// 字符偏移，再在其邻域做指数探测 + 二分微调，避免每次从 0 开始二分
/// （大段文本会触发多次全文 layout，是大书分页慢的主因）。
int _measureFit(String text, TextStyle style, double width, double height) {
  if (text.isEmpty || height <= 0) return 0;
  final tp = _painter(text, style, width);
  if (tp.height <= height) return text.length;

  final pos = tp
      .getPositionForOffset(Offset(width * 0.99, height))
      .offset
      .clamp(0, text.length);
  if (pos <= 0) {
    // 首字符处已溢出，无法容纳任何字符。
    return 0;
  }

  if (_measureHeight(text.substring(0, pos), style, width) <= height) {
    // 边界处未溢出：指数步进找上界，再二分。
    var hi = pos;
    var step = 1;
    while (hi + step <= text.length &&
        _measureHeight(text.substring(0, hi + step), style, width) <= height) {
      hi += step;
      step *= 2;
    }
    var lo = hi;
    var top = (hi + step) > text.length ? text.length : hi + step;
    while (lo < top) {
      final mid = (lo + top + 1) ~/ 2;
      if (_measureHeight(text.substring(0, mid), style, width) <= height) {
        lo = mid;
      } else {
        top = mid - 1;
      }
    }
    return lo;
  }

  // 边界处已溢出：向下二分至 fit。
  var lo = 0;
  var hi = pos;
  while (lo < hi) {
    final mid = (lo + hi + 1) ~/ 2;
    if (_measureHeight(text.substring(0, mid), style, width) <= height) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo;
}
