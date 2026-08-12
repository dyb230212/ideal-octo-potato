import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../../models/models.dart';

/// 将章节 HTML 解析为可分页的内容块序列，图片顺序与文本保持一致。
class HtmlBlockParser {
  static const _blockTags = {
    'p', 'div', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6',
    'li', 'blockquote', 'section', 'article',
  };

  /// [cacheDir]：EPUB 图片落盘目录（图片 src 已重写为 local://path）。
  final String cacheDir;
  final Map<String, Uint8List> images;

  const HtmlBlockParser({this.cacheDir = '', this.images = const {}});

  List<ContentBlock> parse(String html) {
    final blocks = <ContentBlock>[];
    final buffer = StringBuffer();
    var pendingType = ContentBlockType.paragraph;
    var headingLevel = 0;

    void flush() {
      var text = _cleanText(buffer.toString());
      if (text.isNotEmpty) {
        blocks.add(ContentBlock(
          type: pendingType,
          text: text,
          headingLevel: headingLevel,
        ));
      }
      buffer.clear();
    }

    final tagPattern = RegExp(r'<(/?)([a-zA-Z][a-zA-Z0-9]*)([^>]*)>');
    var pos = 0;
    for (final m in tagPattern.allMatches(html)) {
      if (m.start > pos) buffer.write(html.substring(pos, m.start));
      final isClose = m.group(1) == '/';
      final tag = m.group(2)!.toLowerCase();
      final attrs = m.group(3) ?? '';
      pos = m.end;

      if (tag == 'img' && !isClose) {
        flush();
        final src = RegExp(r'''src=["']([^"']+)["']''')
            .firstMatch(attrs)
            ?.group(1);
        if (src != null) {
          final block = _makeImageBlock(src, cacheDir, images);
          if (block != null) blocks.add(block);
        }
      } else if (tag == 'br' && !isClose) {
        buffer.write('\n');
      } else if (_blockTags.contains(tag)) {
        flush();
        if (!isClose) {
          final t = _typeForTag(tag);
          pendingType = t;
          headingLevel = t == ContentBlockType.heading
              ? int.tryParse(tag.substring(1)) ?? 1
              : 0;
        } else {
          pendingType = ContentBlockType.paragraph;
          headingLevel = 0;
        }
      }
    }
    if (pos < html.length) buffer.write(html.substring(pos));
    flush();
    return blocks;
  }

  static ContentBlockType _typeForTag(String tag) {
    if (RegExp(r'^h[1-6]$').hasMatch(tag)) return ContentBlockType.heading;
    if (tag == 'blockquote') return ContentBlockType.quote;
    return ContentBlockType.paragraph;
  }

  static ContentBlock? _makeImageBlock(
      String src, String cacheDir, Map<String, Uint8List> images) {
    String? path;
    if (src.startsWith('local://')) {
      path = src.substring('local://'.length);
    } else if (cacheDir.isNotEmpty) {
      final candidate = p.join(cacheDir, 'images', p.basename(src));
      if (File(candidate).existsSync()) path = candidate;
    }

    double? aspect;
    if (path != null && File(path).existsSync()) {
      try {
        final decoded = img.decodeImage(File(path).readAsBytesSync());
        if (decoded != null && decoded.height > 0) {
          aspect = decoded.width / decoded.height;
        }
      } catch (_) {}
    }
    if (aspect == null) {
      final bytes = images[src];
      if (bytes != null) {
        try {
          final decoded = img.decodeImage(bytes);
          if (decoded != null && decoded.height > 0) {
            aspect = decoded.width / decoded.height;
          }
        } catch (_) {}
      }
    }

    return ContentBlock(
      type: ContentBlockType.image,
      text: src,
      imagePath: path,
      imageAspect: aspect ?? 1.0,
    );
  }

  static String _cleanText(String raw) {
    var t = raw.replaceAll(RegExp(r'<[^>]+>'), '');
    t = _decodeEntities(t);
    t = t.replaceAll(RegExp(r'[ \t\u00a0]+'), ' ').trim();
    return t;
  }

  static String _decodeEntities(String s) {
    return s
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAllMapped(
          RegExp(r'&#x([0-9a-fA-F]+);'),
          (Match m) => String.fromCharCode(int.parse(m[1]!, radix: 16)),
        )
        .replaceAllMapped(
          RegExp(r'&#(\d+);'),
          (Match m) => String.fromCharCode(int.parse(m[1]!)),
        );
  }
}
