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
  final parser = HtmlBlockParser(cacheDir: layout.imageCacheDir);
  final allPages = <BookPage>[];
  final chapterStart = <int>[];
  for (var ci = 0; ci < chapters.length; ci++) {
    final chapter = chapters[ci];
    chapterStart.add(allPages.length);
    final blocks = parser.parse(chapter.html);
    allPages.addAll(_paginateChapter(ci, blocks, layout));
    onProgress?.call(ci + 1, chapters.length);
    await Future<void>.delayed(Duration.zero);
  }
  if (allPages.isEmpty) {
    allPages.add(BookPage(
      chapterIndex: 0,
      blocks: const [ContentBlock(type: ContentBlockType.paragraph, text: '')],
    ));
    chapterStart.add(0);
  }
  return PaginationResult(pages: allPages, chapterStartPage: chapterStart);
}

List<BookPage> _paginateChapter(
    int chapterIndex, List<ContentBlock> blocks, PageLayout layout) {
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
int _measureFit(String text, TextStyle style, double width, double height) {
  if (text.isEmpty || height <= 0) return 0;
  final tp = _painter(text, style, width);
  if (tp.height <= height) return text.length;

  final pos = tp
      .getPositionForOffset(Offset(width * 0.99, height))
      .offset;
  var lo = 0;
  var hi = pos < text.length ? pos : text.length;
  if (hi <= 0) return 0;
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
