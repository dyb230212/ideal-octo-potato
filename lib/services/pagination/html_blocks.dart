import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../../models/models.dart';

/// 将章节 HTML 解析为可分页的内容块序列，图片顺序与文本保持一致。
class HtmlBlockParser {
  static const _blockTags = {
    'p',
    'div',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'li',
    'blockquote',
    'section',
    'article',
  };

  /// [cacheDir]：EPUB 图片落盘目录（图片 src 已重写为 local://path）。
  final String cacheDir;
  final Map<String, Uint8List> images;

  /// 已解析过的图片宽高比缓存（key 为图片路径/名称），避免重复解码。
  static final Map<String, double> _aspectCache = {};

  const HtmlBlockParser({this.cacheDir = '', this.images = const {}});

  List<ContentBlock> parse(String html) {
    final blocks = <ContentBlock>[];
    final buffer = StringBuffer();
    var pendingType = ContentBlockType.paragraph;
    var headingLevel = 0;

    void flush() {
      var text = _cleanText(buffer.toString());
      if (text.isNotEmpty) {
        blocks.add(
          ContentBlock(
            type: pendingType,
            text: text,
            headingLevel: headingLevel,
          ),
        );
      }
      buffer.clear();
    }

    final tagPattern = RegExp(
      r'<(/?)([a-zA-Z][a-zA-Z0-9]*)([^>]*)>',
      caseSensitive: false,
    );
    var pos = 0;
    for (final m in tagPattern.allMatches(html)) {
      if (m.start > pos) buffer.write(html.substring(pos, m.start));
      final isClose = m.group(1) == '/';
      final tag = m.group(2)!.toLowerCase();
      final attrs = m.group(3) ?? '';
      pos = m.end;

      if (tag == 'img' && !isClose) {
        flush();
        final src = _attrValue(attrs, 'src');
        if (src != null) {
          final block = _makeImageBlock(src, cacheDir, images);
          if (block != null) blocks.add(block);
        }
      } else if (tag == 'image' && !isClose) {
        // SVG <image> 标签：href / xlink:href 优先，其次 src。
        flush();
        final src =
            _attrValue(attrs, 'href') ??
            _attrValue(attrs, 'xlink:href') ??
            _attrValue(attrs, 'src');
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
    String src,
    String cacheDir,
    Map<String, Uint8List> images,
  ) {
    String? path;
    if (src.startsWith('local://')) {
      path = src.substring('local://'.length);
    } else if (cacheDir.isNotEmpty) {
      final candidate = p.join(cacheDir, 'images', p.basename(src));
      if (File(candidate).existsSync()) path = candidate;
    }
    if (path == null && cacheDir.isNotEmpty) {
      // 兜底：在缓存目录中按文件名匹配。
      final base = p.basename(src);
      final imgDir = Directory(p.join(cacheDir, 'images'));
      if (imgDir.existsSync()) {
        for (final f in imgDir.listSync()) {
          if (f is File && p.basename(f.path) == base) {
            path = f.path;
            break;
          }
        }
      }
    }

    double? aspect;
    final cacheKey = '$cacheDir|$path|$src';
    final cached = _aspectCache[cacheKey];
    if (cached != null) {
      aspect = cached;
    } else {
      if (path != null && File(path).existsSync()) {
        try {
          final decoded = img.decodeImage(File(path).readAsBytesSync());
          if (decoded != null && decoded.height > 0) {
            aspect = decoded.width / decoded.height;
          }
        } catch (_) {}
      }
      if (aspect == null) {
        final bytes = _imageBytesFor(src, images);
        if (bytes != null) {
          try {
            final decoded = img.decodeImage(bytes);
            if (decoded != null && decoded.height > 0) {
              aspect = decoded.width / decoded.height;
            }
          } catch (_) {}
        }
      }
      if (aspect != null) _aspectCache[cacheKey] = aspect;
    }

    return ContentBlock(
      type: ContentBlockType.image,
      text: src,
      imagePath: path,
      imageAspect: aspect ?? 1.0,
    );
  }

  /// 从 images 映射中查找 [src] 对应的字节：先精确匹配，再按 basename 匹配。
  static Uint8List? _imageBytesFor(String src, Map<String, Uint8List> images) {
    if (images.isEmpty) return null;
    final direct = images[src];
    if (direct != null) return direct;
    final base = p.basename(src).toLowerCase();
    for (final entry in images.entries) {
      if (p.basename(entry.key).toLowerCase() == base) return entry.value;
    }
    return null;
  }

  /// 从标签属性字符串中提取 [name] 的值（支持 src/href/xlink:href，大小写不敏感）。
  static String? _attrValue(String attrs, String name) {
    final escaped = RegExp.escape(name);
    final m = RegExp(
      '$escaped\\s*=\\s*("([^"]*)"|\'([^\']*)\'|[^\\s>]+)',
      caseSensitive: false,
    ).firstMatch(attrs);
    if (m == null) return null;
    return m.group(2) ?? m.group(3) ?? m.group(1);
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
