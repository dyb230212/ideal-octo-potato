import 'dart:async';
import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../database/app_database.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/app_settings_service.dart';
import '../services/book_service.dart';
import '../services/pagination/paginator.dart';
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
  final _battery = Battery();

  BookContent? _content;
  bool _loading = true;
  String? _error;
  bool _paginating = false;

  List<BookPage> _pages = [];
  List<int> _chapterStartPage = [];
  int _pageIndex = 0;
  PageLayout? _layout;
  Size? _lastSize;
  double _initialPosition = 0;
  double? _pendingScrollOffset;
  bool _paginateInFlight = false;

  int _totalSeconds = 0;
  int _sessionSeconds = 0;
  Timer? _timer;
  Timer? _batteryTimer;
  DateTime _lastSave = DateTime.now();

  String _clock = '';
  int? _batteryLevel;

  bool _controlsVisible = false;

  PageController? _pageController;
  ScrollController? _scrollController;
  PdfControllerPinch? _pdfController;
  double _pdfProgress = 0;
  int _pdfPages = 0;

  AnimationController? _turnController;
  int? _turnTarget;

  bool get _isPdf => widget.book.format == BookFormat.pdf;
  PageTurnMode get _mode => _settings.turnMode;
  bool get _isScrollMode => !_isPdf && _mode == PageTurnMode.scroll;
  bool get _isVerticalMode => !_isPdf && _mode == PageTurnMode.vertical;
  bool get _isAnimatedTurn =>
      !_isPdf &&
      (_mode == PageTurnMode.curl ||
          _mode == PageTurnMode.cover ||
          _mode == PageTurnMode.none);

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettingsChanged);
    _init();
  }

  Future<void> _init() async {
    try {
      final progress =
          await AppDatabase.instance.getProgress(widget.book.id!);
      if (progress != null) {
        _totalSeconds = progress.totalSeconds;
        _initialPosition = progress.position;
      }
      if (_isPdf) {
        await _initPdf(progress);
      } else {
        final content = await BookService.instance.getContent(widget.book);
        if (!mounted) return;
        setState(() {
          _content = content;
          _loading = false;
        });
        _turnController = AnimationController(
            vsync: this, duration: const Duration(milliseconds: 380));
        _scrollController = ScrollController();
        _scrollController!.addListener(_onScroll);
      }
      _startTimer();
      _startClock();
      _loadBattery();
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

  void _onSettingsChanged() {
    final size = _lastSize;
    if (size == null || _content == null || _isPdf) return;
    final layout = _layoutFor(size);
    if (_needsRepaginate(layout)) {
      _schedulePaginate(layout);
    }
    if (_mode == PageTurnMode.scroll) {
      setState(() {});
    }
  }

  PageLayout _layoutFor(Size size) {
    final rs = _settings.readerSettings;
    return PageLayout(
      width: size.width - 2 * rs.marginH,
      height: size.height - 2 * rs.marginV,
      fontSize: rs.fontSize,
      lineHeight: rs.lineHeight,
      letterSpacing: rs.letterSpacing,
      fontFamily: rs.fontFamily,
      maxImageHeight: (size.height - 2 * rs.marginV) * 0.5,
      imageCacheDir: _content?.cacheDir ?? '',
    );
  }

  bool _needsRepaginate(PageLayout layout) {
    final old = _layout;
    if (old == null) return true;
    return old.width != layout.width ||
        old.height != layout.height ||
        old.fontSize != layout.fontSize ||
        old.lineHeight != layout.lineHeight ||
        old.letterSpacing != layout.letterSpacing ||
        old.fontFamily != layout.fontFamily;
  }

  Future<void> _schedulePaginate(PageLayout layout) async {
    if (_paginateInFlight || _content == null) return;
    _paginateInFlight = true;
    setState(() => _paginating = true);
    try {
      final result = await paginateBook(_content!.chapters, layout);
      if (!mounted) return;
      final firstTime = _layout == null;
      final oldChapter =
          _pages.isEmpty ? 0 : _pages[_pageIndex].chapterIndex;
      setState(() {
        _layout = layout;
        _pages = result.pages;
        _chapterStartPage = result.chapterStartPage;
        _paginating = false;
        _turnTarget = null;
        if (_pages.isEmpty) {
          _pageIndex = 0;
        } else if (firstTime) {
          _pageIndex = ((_initialPosition * (_pages.length - 1)).round())
              .clamp(0, _pages.length - 1);
        } else {
          _pageIndex = _restoreIndex(oldChapter, result);
        }
        _pageController?.dispose();
        _pageController = PageController(initialPage: _pageIndex);
      });
      if (firstTime && _pendingScrollOffset == null && _initialPosition > 0) {
        _pendingScrollOffset = _initialPosition * _pageHeight;
      }
      _restoreScroll();
    } finally {
      _paginateInFlight = false;
    }
  }

  int _restoreIndex(int chapter, PaginationResult result) {
    if (result.pages.isEmpty) return 0;
    if (chapter >= result.chapterStartPage.length) {
      return result.pages.length - 1;
    }
    return result.chapterStartPage[chapter].clamp(0, result.pages.length - 1);
  }

  double get _pageHeight => _lastSize?.height ?? 0;

  void _restoreScroll() {
    final offset = _pendingScrollOffset;
    if (offset == null || !_isScrollMode) {
      _pendingScrollOffset = null;
      return;
    }
    _pendingScrollOffset = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController?.hasClients == true) {
        _scrollController!.jumpTo(offset);
      }
    });
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    _timer?.cancel();
    _batteryTimer?.cancel();
    _saveProgress();
    _pageController?.dispose();
    _scrollController?.dispose();
    _turnController?.dispose();
    super.dispose();
  }

  // ---------- 状态栏 ----------

  void _startClock() {
    _updateClock();
    Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) _updateClock();
    });
  }

  void _updateClock() {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    _clock = '${two(now.hour)}:${two(now.minute)}';
    if (mounted) setState(() {});
  }

  Future<void> _loadBattery() async {
    try {
      final level = await _battery.batteryLevel;
      if (mounted) setState(() => _batteryLevel = level);
    } catch (_) {}
    _batteryTimer =
        Timer.periodic(const Duration(seconds: 60), (_) async {
      try {
        final level = await _battery.batteryLevel;
        if (mounted) setState(() => _batteryLevel = level);
      } catch (_) {}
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

  Future<void> _saveProgress() async {
    if (_loading || _error != null || _isPdf) return;
    if (_pages.isEmpty) return;
    final total = _totalSeconds + _sessionSeconds;
    final position =
        _pages.length <= 1 ? 0.0 : _pageIndex / (_pages.length - 1);
    final chapter = _pages[_pageIndex].chapterIndex;
    await AppDatabase.instance.saveProgress(ReadingProgress(
      bookId: widget.book.id!,
      chapterIndex: chapter,
      position: position.clamp(0.0, 1.0),
      totalSeconds: total,
      lastReadAt: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  // ---------- 导航 ----------

  void _goToChapter(int index) {
    if (_chapterStartPage.isEmpty || _pages.isEmpty) return;
    index = index.clamp(0, _chapterStartPage.length - 1);
    _goToPage(_chapterStartPage[index]);
  }

  void _goToBookmark(Bookmark mark) {
    if (_chapterStartPage.isEmpty || _pages.isEmpty) return;
    final ci = mark.chapterIndex.clamp(0, _chapterStartPage.length - 1);
    final start = _chapterStartPage[ci];
    final end = ci + 1 < _chapterStartPage.length
        ? _chapterStartPage[ci + 1]
        : _pages.length;
    final chapterPages = end - start;
    final offset = chapterPages <= 1
        ? 0
        : (mark.position * (chapterPages - 1)).round();
    _goToPage(start + offset);
  }

  void _goToPage(int index) {
    if (_pages.isEmpty) return;
    index = index.clamp(0, _pages.length - 1);
    if (_isScrollMode) {
      _scrollController?.animateTo(
        index * _pageHeight,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else if (_mode == PageTurnMode.slide || _mode == PageTurnMode.vertical) {
      if (_pageController?.hasClients == true) {
        _pageController!.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        setState(() => _pageIndex = index);
      }
    } else {
      _turnToPage(index);
    }
  }

  void _turnToPage(int target) {
    if (_pages.isEmpty) return;
    target = target.clamp(0, _pages.length - 1);
    if (target == _pageIndex) return;
    if (_mode == PageTurnMode.none) {
      setState(() => _pageIndex = target);
      _saveProgress();
      return;
    }
    if (_turnController?.isAnimating == true) return;
    setState(() => _turnTarget = target);
    _turnController!.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        _pageIndex = target;
        _turnTarget = null;
      });
      _saveProgress();
    });
  }

  void _hideControls() => setState(() => _controlsVisible = false);

  void _toggleControls() => setState(() => _controlsVisible = !_controlsVisible);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      _lastSize = size;
      if (_content != null && !_isPdf && !_paginateInFlight) {
        final layout = _layoutFor(size);
        if (_needsRepaginate(layout)) {
          _schedulePaginate(layout);
        }
      }
      final bg = Color(_settings.readerSettings.backgroundColor);
      final textColor =
          bg.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
      return Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: _buildBody(textColor)),
              if (_settings.readerSettings.statusBarEnabled)
                _buildStatusBar(textColor),
              if (_controlsVisible) _buildControls(context, bg, textColor),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildStatusBar(Color textColor) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_clock, style: TextStyle(fontSize: 12, color: textColor)),
              Text(
                _isPdf
                    ? '${_pdfProgress == 0 ? 1 : ((_pdfProgress * _pdfPages).round()).clamp(1, _pdfPages)} / $_pdfPages'
                    : '${_pages.isEmpty ? 1 : _pageIndex + 1} / ${_pages.isEmpty ? 1 : _pages.length}',
                style: TextStyle(fontSize: 12, color: textColor),
              ),
              if (_batteryLevel != null)
                Row(
                  children: [
                    Icon(
                      _batteryLevel! > 80
                          ? Icons.battery_full
                          : _batteryLevel! > 50
                              ? Icons.battery_5_bar
                              : _batteryLevel! > 20
                                  ? Icons.battery_3_bar
                                  : Icons.battery_1_bar,
                      size: 14,
                      color: textColor,
                    ),
                    const SizedBox(width: 2),
                    Text('$_batteryLevel%',
                        style: TextStyle(fontSize: 12, color: textColor)),
                  ],
                ),
            ],
          ),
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
    if (_paginating && _pages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pages.isEmpty) {
      return const Center(child: Text('No content'));
    }
    if (_isScrollMode) return _buildScrollList();
    if (_isVerticalMode) return _buildPageView(vertical: true);
    if (_isAnimatedTurn) return _buildTurnContainer();
    return _buildPageView();
  }

  // ---------- 页面渲染 ----------

  Widget _buildPage(int index) {
    final rs = _settings.readerSettings;
    final bg = Color(rs.backgroundColor);
    final textColor =
        bg.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
    final page = _pages[index];
    final contentW = (_lastSize?.width ?? 0) - 2 * rs.marginH;
    return Container(
      color: bg,
      padding: EdgeInsets.symmetric(
        horizontal: rs.marginH,
        vertical: rs.marginV,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final block in page.blocks)
            _buildBlock(block, rs, textColor, contentW),
        ],
      ),
    );
  }

  Widget _buildBlock(ContentBlock block, ReaderSettings rs, Color textColor,
      double contentW) {
    final style = _layout?.styleFor(block) ?? _fallbackStyle(rs, block);
    switch (block.type) {
      case ContentBlockType.image:
        final aspect = block.imageAspect ?? 1.0;
        var h = contentW / aspect;
        final maxH = _layout?.maxImageHeight ?? 240;
        if (h > maxH) h = maxH;
        final path = block.imagePath;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(
            width: contentW,
            height: h,
            child: path != null && File(path).existsSync()
                ? Image.file(
                    File(path),
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  )
                : Container(
                    color: textColor.withValues(alpha: 0.06),
                    child: Icon(Icons.image_outlined, color: textColor),
                  ),
          ),
        );
      case ContentBlockType.title:
      case ContentBlockType.heading:
      case ContentBlockType.quote:
      case ContentBlockType.paragraph:
      case ContentBlockType.spacer:
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            block.text,
            style: style.copyWith(color: textColor),
          ),
        );
    }
  }

  TextStyle _fallbackStyle(ReaderSettings rs, ContentBlock block) {
    return TextStyle(
      fontSize: rs.fontSize,
      height: rs.lineHeight,
      letterSpacing: rs.letterSpacing,
    );
  }

  // ---------- 滚动模式 ----------

  Widget _buildScrollList() {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.zero,
      itemCount: _pages.length,
      itemExtent: _pageHeight,
      itemBuilder: (context, index) => _buildPage(index),
    );
  }

  void _onScroll() {
    final sc = _scrollController;
    if (sc == null || !sc.hasClients || _pageHeight <= 0) return;
    final idx = (sc.offset / _pageHeight)
        .round()
        .clamp(0, _pages.isEmpty ? 0 : _pages.length - 1);
    if (idx != _pageIndex) setState(() => _pageIndex = idx);
    if (DateTime.now().difference(_lastSave).inSeconds < 2) return;
    _lastSave = DateTime.now();
    _saveProgress();
  }

  // ---------- PageView 模式 ----------

  Widget _buildPageView({bool vertical = false}) {
    return PageView.builder(
      controller: _pageController,
      scrollDirection: vertical ? Axis.vertical : Axis.horizontal,
      itemCount: _pages.length,
      onPageChanged: (index) {
        _pageIndex = index;
        _saveProgress();
      },
      itemBuilder: (context, index) => _buildPage(index),
    );
  }

  // ---------- 动画模式（curl/cover/none） ----------

  Widget _buildTurnContainer() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleControls,
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v.abs() < 80) return;
        _turnToPage(v < 0 ? _pageIndex + 1 : _pageIndex - 1);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildPage(_pageIndex),
          if (_turnTarget != null)
            AnimatedBuilder(
              animation: _turnController!,
              builder: (context, _) => _buildTurnLayer(),
            ),
        ],
      ),
    );
  }

  Widget _buildTurnLayer() {
    final target = _turnTarget!;
    final mode = _mode;
    final bg = Color(_settings.readerSettings.backgroundColor);
    final targetPage = _buildPage(target);
    if (mode == PageTurnMode.none) return targetPage;
    final t = Curves.easeOutCubic.transform(_turnController!.value);
    final width = _lastSize?.width ?? 0;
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

  // ---------- PDF ----------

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

  // ---------- 控制栏 ----------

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
    if (_pages.isEmpty) return 0;
    return _pages.length <= 1 ? 0 : _pageIndex / (_pages.length - 1);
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
                if (!_isPdf && _pages.isNotEmpty)
                  Text(
                    _content!.chapters[_pages[_pageIndex].chapterIndex].title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : Colors.black54),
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
        currentIndex: _pages.isEmpty ? 0 : _pages[_pageIndex].chapterIndex,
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
    if (_pages.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final page = _pages[_pageIndex];
    final ci = page.chapterIndex;
    final start = _chapterStartPage[ci];
    final end = ci + 1 < _chapterStartPage.length
        ? _chapterStartPage[ci + 1]
        : _pages.length;
    final chapterPages = end - start;
    final position = chapterPages <= 1
        ? 0.0
        : ((_pageIndex - start) / (chapterPages - 1)).clamp(0.0, 1.0);
    final textBlock = page.blocks
        .where((b) => b.text.isNotEmpty)
        .map((b) => b.text)
        .join(' ');
    final snippet =
        textBlock.length > 60 ? textBlock.substring(0, 60) : textBlock;
    await AppDatabase.instance.insertBookmark(Bookmark(
      bookId: widget.book.id!,
      chapterIndex: ci,
      position: position,
      text: snippet.isEmpty
          ? _content!.chapters[ci].title
          : snippet,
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
        currentChapter: _pages.isEmpty ? 0 : _pages[_pageIndex].chapterIndex,
        onJump: (mark) {
          Navigator.pop(context);
          _goToBookmark(mark);
        },
      ),
    );
  }

  String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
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
                      if (content == null ||
                          widget.currentChapter >= content.chapters.length) {
                        return;
                      }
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
