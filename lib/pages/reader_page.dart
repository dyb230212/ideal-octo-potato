import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:pdfx/pdfx.dart';

import '../database/app_database.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/app_settings_service.dart';
import '../services/book_service.dart';
import 'reader_settings_sheet.dart';
import 'search_page.dart';
import 'toc_sheet.dart';

class ReaderPage extends StatefulWidget {
  final Book book;

  const ReaderPage({super.key, required this.book});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage>
    with SingleTickerProviderStateMixin {
  final _settings = AppSettingsService.instance;

  BookContent? _content;
  bool _loading = true;
  String? _error;

  int _chapterIndex = 0;
  int _totalSeconds = 0;
  int _sessionSeconds = 0;
  Timer? _timer;
  DateTime _lastSave = DateTime.now();

  bool _controlsVisible = false;

  PageController? _pageController;
  ScrollController? _scrollController;
  PdfControllerPinch? _pdfController;
  double _pdfProgress = 0;
  int _pdfPages = 0;

  AnimationController? _turnController;
  int? _turnTarget;

  bool get _isPdf => widget.book.format == BookFormat.pdf;
  bool get _isScrollMode =>
      !_isPdf && _settings.turnMode == PageTurnMode.scroll;
  bool get _isVerticalMode =>
      !_isPdf && _settings.turnMode == PageTurnMode.vertical;
  bool get _isAnimatedTurn =>
      !_isPdf &&
      (_settings.turnMode == PageTurnMode.curl ||
          _settings.turnMode == PageTurnMode.cover ||
          _settings.turnMode == PageTurnMode.none);

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final progress =
          await AppDatabase.instance.getProgress(widget.book.id!);
      if (progress != null) {
        _chapterIndex = progress.chapterIndex;
        _totalSeconds = progress.totalSeconds;
      }
      if (_isPdf) {
        await _initPdf(progress);
      } else {
        final content = await BookService.instance.getContent(widget.book);
        if (!mounted) return;
        setState(() {
          _content = content;
          _chapterIndex =
              _chapterIndex.clamp(0, content.chapters.length - 1);
          _loading = false;
        });
        _pageController = PageController(
            initialPage: _chapterIndex, keepPage: true);
        _scrollController = ScrollController();
        _scrollController!.addListener(_onScroll);
        _turnController =
            AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
        if (progress != null && _isScrollMode) {
          _restoreScrollAfterBuild(progress.position);
        }
      }
      _startTimer();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  Future<void> _initPdf(ReadingProgress? progress) async {
    try {
      final docFuture = PdfDocument.openFile(widget.book.filePath);
      final doc = await docFuture;
      if (!mounted) {
        await doc.close();
        return;
      }
      setState(() {
        _pdfPages = doc.pagesCount;
        _loading = false;
      });
      final initialPage =
          (progress?.position ?? 0) * doc.pagesCount - 1 < 0
              ? 1
              : (((progress?.position ?? 0) * doc.pagesCount - 1).round())
                  .clamp(1, doc.pagesCount);
      _pdfController = PdfControllerPinch(
        document: docFuture,
        initialPage: initialPage,
      );
      _pdfProgress = initialPage / doc.pagesCount;
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  void _restoreScrollAfterBuild(double position) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scrollController == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController!.hasClients) {
          final target = _scrollController!.position.maxScrollExtent * position;
          _scrollController!.jumpTo(target);
        }
      });
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!mounted) return;
      _sessionSeconds++;
      if (DateTime.now().difference(_lastSave).inSeconds >= 10) {
        _lastSave = DateTime.now();
        await _saveProgress();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveProgress();
    _pageController?.dispose();
    _scrollController?.dispose();
    _turnController?.dispose();
    super.dispose();
  }

  Future<void> _saveProgress() async {
    if (_loading || _error != null) return;
    final total = _totalSeconds + _sessionSeconds;
    double position;
    int chapter;
    if (_isPdf) {
      chapter = 0;
      position = _pdfProgress;
    } else if (_isScrollMode && _scrollController?.hasClients == true) {
      final max = _scrollController!.position.maxScrollExtent;
      position =
          max <= 0 ? 0 : _scrollController!.offset / max;
      chapter = _chapterIndex;
    } else {
      chapter = _chapterIndex;
      final totalChapters =
          (_content?.chapters.length ?? 1);
      position = totalChapters <= 1
          ? (chapter >= totalChapters - 1 ? 1 : 0)
          : chapter / (totalChapters - 1);
    }
    position = position.clamp(0.0, 1.0);
    await AppDatabase.instance.saveProgress(ReadingProgress(
      bookId: widget.book.id!,
      chapterIndex: chapter,
      position: position,
      totalSeconds: total,
      lastReadAt: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  void _goToChapter(int index) {
    _turnController?.stop();
    setState(() {
      _chapterIndex = index;
      _turnTarget = null;
    });
    _hideControls();
    if (_isScrollMode) {
      final content = _content;
      if (content != null && content.chapters.length > 1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController != null && _scrollController!.hasClients) {
            final target = _scrollController!.position.maxScrollExtent *
                (index / (content.chapters.length - 1));
            _scrollController!.animateTo(
              target,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
            );
          }
        });
      }
    } else if (_pageController != null && _pageController!.hasClients) {
      _pageController!.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
    _saveProgress();
  }

  void _hideControls() => setState(() => _controlsVisible = false);

  void _toggleControls() =>
      setState(() => _controlsVisible = !_controlsVisible);

  @override
  Widget build(BuildContext context) {
    final bg = Color(_settings.readerSettings.backgroundColor);
    final textColor =
        bg.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: _buildBody(textColor)),
            if (_controlsVisible) _buildControls(context, bg, textColor),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(Color textColor) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    if (_isPdf) {
      return _buildPdfView();
    }
    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
        if (_isScrollMode) return _buildScrollView();
        if (_isVerticalMode) return _buildPageView(vertical: true);
        if (_isAnimatedTurn) return _buildTurnContainer();
        return _buildPageView();
      },
    );
  }

  Widget _buildPageView({bool vertical = false}) {
    final chapters = _content!.chapters;
    return PageView.builder(
      controller: _pageController,
      scrollDirection: vertical ? Axis.vertical : Axis.horizontal,
      itemCount: chapters.length,
      onPageChanged: (index) {
        _chapterIndex = index;
        _saveProgress();
      },
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: _toggleControls,
          child: _ChapterView(
            chapter: chapters[index],
            key: ValueKey(
                'page-$index-${_settings.readerSettings.hashCode}-${_settings.turnMode.name}'),
          ),
        );
      },
    );
  }

  Widget _buildScrollView() {
    final chapters = _content!.chapters;
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.zero,
      itemCount: chapters.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: _toggleControls,
          child: _ChapterView(
            chapter: chapters[index],
            showTitle: true,
            key: ValueKey('scroll-$index-${_settings.readerSettings.hashCode}'),
          ),
        );
      },
    );
  }

  Widget _buildTurnContainer() {
    final chapters = _content!.chapters;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleControls,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v.abs() < 80) return;
        _turnTo(v < 0 ? _chapterIndex + 1 : _chapterIndex - 1);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          _ChapterView(
            chapter: chapters[_chapterIndex],
            key: ValueKey(
                'turn-${_chapterIndex}-${_settings.readerSettings.hashCode}-${_settings.turnMode.name}'),
          ),
          if (_turnTarget != null)
            AnimatedBuilder(
              animation: _turnController!,
              builder: (context, _) => _buildTurnLayer(chapters),
            ),
        ],
      ),
    );
  }

  Widget _buildTurnLayer(List<BookChapter> chapters) {
    final target = _turnTarget!;
    final mode = _settings.turnMode;
    final bg = Color(_settings.readerSettings.backgroundColor);
    final targetPage = _ChapterView(
      chapter: chapters[target],
      key: ValueKey('turnlayer-$target-${_settings.readerSettings.hashCode}'),
    );
    if (mode == PageTurnMode.none) return targetPage;
    final t = Curves.easeOutCubic.transform(_turnController!.value);
    final width = MediaQuery.of(context).size.width;
    if (mode == PageTurnMode.cover) {
      return ClipRect(
        child: Container(
          color: bg,
          child: Transform.translate(
            offset: Offset((1 - t) * width, 0),
            child: targetPage,
          ),
        ),
      );
    }
    return Transform.translate(
      offset: Offset((1 - t) * width * 0.96, (1 - t) * 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3 * (1 - t)),
              blurRadius: 18 * (1 - t) + 4,
              offset: Offset(-8 * (1 - t), 2 * (1 - t)),
            ),
          ],
        ),
        child: Transform.rotate(
          angle: (1 - t) * -0.05,
          child: ClipRect(child: targetPage),
        ),
      ),
    );
  }

  void _turnTo(int target) {
    final content = _content;
    if (content == null || content.chapters.isEmpty) return;
    if (_turnController?.isAnimating == true) return;
    target = target.clamp(0, content.chapters.length - 1);
    if (target == _chapterIndex) return;
    if (_settings.turnMode == PageTurnMode.none) {
      setState(() => _chapterIndex = target);
      _saveProgress();
      return;
    }
    setState(() {
      _turnTarget = target;
    });
    _turnController!.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        _chapterIndex = target;
        _turnTarget = null;
      });
      _saveProgress();
    });
  }

  void _onScroll() {
    if (DateTime.now().difference(_lastSave).inSeconds < 2) return;
    _lastSave = DateTime.now();
    // 当前章节估算
    if (_scrollController != null && _scrollController!.hasClients) {
      final max = _scrollController!.position.maxScrollExtent;
      if (max > 0) {
        final ratio = _scrollController!.offset / max;
        final idx =
            (ratio * (_content!.chapters.length - 1)).round().clamp(0, _content!.chapters.length - 1);
        if (idx != _chapterIndex) {
          setState(() => _chapterIndex = idx);
        }
      }
    }
    _saveProgress();
  }

  Widget _buildPdfView() {
    final controller = _pdfController;
    if (controller == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: _toggleControls,
      child: PdfViewPinch(
        controller: controller,
        padding: 8,
        onPageChanged: (page) {
          _pdfProgress = page / _pdfPages;
          _saveProgress();
        },
        builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
          options: const DefaultBuilderOptions(
            loaderSwitchDuration: Duration(milliseconds: 200),
          ),
          documentLoaderBuilder: (_) =>
              const Center(child: CircularProgressIndicator()),
          pageLoaderBuilder: (_) =>
              const Center(child: CircularProgressIndicator()),
          errorBuilder: (_, error) => Center(child: Text('$error')),
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context, Color bg, Color textColor) {
    final l10n = AppLocalizations.of(context)!;
    final progressText = _isPdf
        ? '${(_pdfProgress * 100).round()}%'
        : '${(_currentPercent * 100).round()}%';
    return Column(
      children: [
        _buildTopBar(context, l10n),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _hideControls,
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.12),
            ),
          ),
        ),
        _buildBottomBar(context, l10n, progressText),
      ],
    );
  }

  double get _currentPercent {
    if (_isPdf) return _pdfProgress;
    if (_isScrollMode && _scrollController?.hasClients == true) {
      final max = _scrollController!.position.maxScrollExtent;
      return max <= 0 ? 0 : _scrollController!.offset / max;
    }
    final total = _content?.chapters.length ?? 1;
    return total <= 1 ? 0 : _chapterIndex / (total - 1);
  }

  Widget _buildTopBar(BuildContext context, AppLocalizations l10n) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (!_isPdf && _content != null)
                  Text(
                    _content!.chapters[_chapterIndex].title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? Colors.white70
                            : Colors.black54),
                  ),
              ],
            ),
          ),
          if (!_isPdf)
            IconButton(
              icon: const Icon(Icons.auto_stories_outlined),
              tooltip: l10n.pageTurnMode,
              onPressed: () {
                final modes = PageTurnMode.values;
                final idx = modes.indexOf(_settings.turnMode);
                _settings.setTurnMode(modes[(idx + 1) % modes.length]);
              },
            ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: l10n.readingSettings,
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Theme.of(context).colorScheme.surface,
              builder: (_) => const ReaderSettingsSheet(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
      BuildContext context, AppLocalizations l10n, String progressText) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${l10n.progress} $progressText',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  '${l10n.thisSession} ${_formatDuration(_sessionSeconds)}'
                  ' · ${l10n.readingTime} ${_formatDuration(_totalSeconds + _sessionSeconds)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (!_isPdf)
                IconButton(
                  icon: const Icon(Icons.format_list_bulleted),
                  tooltip: l10n.tableOfContents,
                  onPressed: () => _openToc(context, l10n),
                ),
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: l10n.searchInBook,
                onPressed: _isPdf ? null : () => _openSearch(context, l10n),
              ),
              if (!_isPdf)
                IconButton(
                  icon: const Icon(Icons.bookmark_add_outlined),
                  tooltip: l10n.addBookmark,
                  onPressed: () => _addBookmarkAtCurrent(context),
                ),
              IconButton(
                icon: const Icon(Icons.bookmarks_outlined),
                tooltip: l10n.bookmarks,
                onPressed: () => _openBookmarks(context, l10n),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  void _openToc(BuildContext context, AppLocalizations l10n) {
    if (_content == null) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      builder: (_) => TocSheet(
        title: l10n.tableOfContents,
        chapters: _content!.chapters,
        currentIndex: _chapterIndex,
        onSelect: (index) {
          Navigator.pop(context);
          _goToChapter(index);
        },
      ),
    );
  }

  void _openSearch(BuildContext context, AppLocalizations l10n) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SearchPage(
        book: widget.book,
        onSelect: (hit) {
          Navigator.of(context).pop();
          _goToChapter(hit.chapterIndex);
        },
      ),
    ));
  }

  Future<void> _addBookmarkAtCurrent(BuildContext context) async {
    final content = _content;
    if (content == null || content.chapters.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final chapterIndex =
        _chapterIndex.clamp(0, content.chapters.length - 1);
    final chapter = content.chapters[chapterIndex];
    final text = BookContent.stripHtml(chapter.html)
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final snippet = text.length > 60 ? text.substring(0, 60) : text;
    double position = 0;
    if (_isScrollMode && _scrollController?.hasClients == true) {
      final max = _scrollController!.position.maxScrollExtent;
      position = max <= 0 ? 0 : _scrollController!.offset / max;
    }
    await AppDatabase.instance.insertBookmark(Bookmark(
      bookId: widget.book.id!,
      chapterIndex: chapterIndex,
      position: position,
      text: snippet.isEmpty ? chapter.title : snippet,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l10n.bookmarkAdded),
      duration: const Duration(seconds: 1),
    ));
  }

  void _openBookmarks(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      builder: (_) => _BookmarkSheet(
        book: widget.book,
        content: _content,
        currentChapter: _chapterIndex,
        onJump: (mark) {
          Navigator.pop(context);
          _goToBookmark(mark);
        },
      ),
    );
  }

  void _goToBookmark(Bookmark mark) {
    final content = _content;
    if (content == null || content.chapters.isEmpty) return;
    final idx = mark.chapterIndex.clamp(0, content.chapters.length - 1);
    _goToChapter(idx);
    if (_isScrollMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController != null && _scrollController!.hasClients) {
          final max = _scrollController!.position.maxScrollExtent;
          if (max > 0) {
            _scrollController!.jumpTo(
                (mark.position * max).clamp(0.0, max));
          }
        }
      });
    }
  }

  String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }
}

class _ChapterView extends StatelessWidget {
  final BookChapter chapter;
  final bool showTitle;

  const _ChapterView({
    super.key,
    required this.chapter,
    this.showTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsService.instance.readerSettings;
    final bg = Color(settings.backgroundColor);
    final textColor = bg.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
    final css =
        'p{margin-bottom:${settings.paragraphSpacing.toInt()}px;}'
        'body{line-height:${settings.lineHeight};}';
    final html = '<style>$css</style>${chapter.html}';

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: settings.marginH,
        vertical: settings.marginV,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle && chapter.title.isNotEmpty) ...[
            Text(
              chapter.title,
              style: TextStyle(
                fontSize: settings.fontSize + 6,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 16),
          ],
          HtmlWidget(
            html,
            key: ValueKey(
                '${chapter.id}-${settings.fontSize}-${settings.paragraphSpacing}-${settings.letterSpacing}-${settings.backgroundColor}'),
            textStyle: TextStyle(
              fontSize: settings.fontSize,
              letterSpacing: settings.letterSpacing,
              height: settings.lineHeight,
              color: textColor,
              fontFamily: settings.fontFamily == 'system'
                  ? null
                  : settings.fontFamily,
            ),
            onErrorBuilder: (context, element, error) {
              return Text(
                BookContent.stripHtml(chapter.html),
                style: TextStyle(
                  fontSize: settings.fontSize,
                  height: settings.lineHeight,
                  letterSpacing: settings.letterSpacing,
                  color: textColor,
                ),
              );
            },
            customWidgetBuilder: (element) {
              if (element.localName == 'img') {
                final src = element.attributes['src'];
                if (src != null && src.startsWith('local://')) {
                  final path = src.substring('local://'.length);
                  if (File(path).existsSync()) {
                    return Image.file(File(path));
                  }
                }
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}

class _BookmarkSheet extends StatefulWidget {
  final Book book;
  final BookContent? content;
  final int currentChapter;
  final ValueChanged<Bookmark> onJump;

  const _BookmarkSheet({
    required this.book,
    required this.content,
    required this.currentChapter,
    required this.onJump,
  });

  @override
  State<_BookmarkSheet> createState() => _BookmarkSheetState();
}

class _BookmarkSheetState extends State<_BookmarkSheet> {
  List<Bookmark> _bookmarks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await AppDatabase.instance.getBookmarks(widget.book.id!);
    if (mounted) setState(() => _bookmarks = list);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(l10n.bookmarks,
                      style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addBookmark),
                    onPressed: () async {
                      final content = widget.content;
                      if (content == null) return;
                      final text = BookContent.stripHtml(
                              content.chapters[widget.currentChapter].html)
                          .replaceAll(RegExp(r'\s+'), ' ')
                          .trim();
                      final snippet = text.length > 60
                          ? text.substring(0, 60)
                          : text;
                      await AppDatabase.instance.insertBookmark(Bookmark(
                        bookId: widget.book.id!,
                        chapterIndex: widget.currentChapter,
                        position: 0,
                        text: snippet,
                        createdAt: DateTime.now().millisecondsSinceEpoch,
                      ));
                      _load();
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _bookmarks.isEmpty
                  ? Center(child: Text(l10n.noBookmarks))
                  : ListView.builder(
                      itemCount: _bookmarks.length,
                      itemBuilder: (context, index) {
                        final mark = _bookmarks[index];
                        final chapterTitle = widget.content != null &&
                                mark.chapterIndex <
                                    widget.content!.chapters.length
                            ? widget.content!.chapters[mark.chapterIndex].title
                            : '${l10n.chapter} ${mark.chapterIndex + 1}';
                        return ListTile(
                          leading: const Icon(Icons.bookmark),
                          title: Text(chapterTitle,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(mark.text,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          onTap: () => widget.onJump(mark),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await AppDatabase.instance
                                  .deleteBookmark(mark.id);
                              _load();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
