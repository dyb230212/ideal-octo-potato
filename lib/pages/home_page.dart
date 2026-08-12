import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/book_service.dart';
import '../services/permission_service.dart';
import '../widgets/book_cover.dart';
import 'reader_page.dart';
import 'settings_page.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0;
  int _filterIndex = 0;
  List<BookWithMeta> _books = [];
  bool _loading = true;
  bool _importing = false;
  bool _selectionMode = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _exitSelection() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelectAll() {
    final visible = _visibleBooks.map((e) => e.book.id!).toSet();
    setState(() {
      if (_selectedIds.containsAll(visible) && visible.isNotEmpty) {
        _selectedIds.removeAll(visible);
      } else {
        _selectedIds.addAll(visible);
      }
    });
  }

  Future<void> _favoriteSelected(bool favorite) async {
    final ids = List<int>.from(_selectedIds);
    for (final id in ids) {
      await AppDatabase.instance.setFavorite(id, favorite);
    }
    _exitSelection();
    await _loadBooks();
  }

  Future<void> _deleteSelected() async {
    final l10n = AppLocalizations.of(context)!;
    final ids = List<int>.from(_selectedIds);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirm),
        content: Text(l10n.deleteSelectedConfirm.replaceAll('%count%', '${ids.length}')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final toDelete = _books
        .where((e) => ids.contains(e.book.id))
        .map((e) => e.book)
        .toList();
    for (final book in toDelete) {
      await BookService.instance.deleteBook(book);
    }
    _exitSelection();
    await _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() => _loading = true);
    final books = await AppDatabase.instance.getAllBooks();
    final list = <BookWithMeta>[];
    for (final book in books) {
      final progress = await AppDatabase.instance.getProgress(book.id!);
      final bookmarkCount =
          await AppDatabase.instance.countBookmarks(book.id!);
      list.add(BookWithMeta(
          book: book, progress: progress, bookmarkCount: bookmarkCount));
    }
    if (!mounted) return;
    setState(() {
      _books = list;
      _loading = false;
    });
  }

  List<BookWithMeta> get _visibleBooks {
    var list = _books;
    if (_filterIndex == 1) {
      list = list.where((e) => e.book.favorite).toList();
    } else if (_filterIndex == 2) {
      list = list
          .where((e) => e.progress != null)
          .toList()
        ..sort((a, b) => (b.progress?.lastReadAt ?? 0)
            .compareTo(a.progress?.lastReadAt ?? 0));
    }
    return list;
  }

  Future<void> _showImportSheet() async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_open_outlined),
              title: Text(l10n.import),
              onTap: () => Navigator.pop(context, 'import'),
            ),
            ListTile(
              leading: const Icon(Icons.search_outlined),
              title: Text(l10n.scan),
              onTap: () => Navigator.pop(context, 'scan'),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open_outlined),
              title: Text(l10n.scanFromDir),
              onTap: () => Navigator.pop(context, 'folder'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case 'import':
        await _runImport(BookService.instance.importFromPicker);
      case 'scan':
        await _runScan();
      case 'folder':
        await _runImport(BookService.instance.scanFromDirectoryPicker);
    }
  }

  Future<void> _runImport(Future<dynamic> Function() action) async {
    if (mounted) setState(() => _importing = true);
    try {
      final result = await action();
      if (mounted) {
        setState(() => _importing = false);
        final count = result is int
            ? result
            : (result is List ? result.length : 0);
        if (count > 0) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                AppLocalizations.of(context)!.libraryUpdated.replaceAll(
                    '%count%', '$count')),
          ));
        }
        await _loadBooks();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _importing = false);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${AppLocalizations.of(context)!.openFailed}: $e')));
      }
    }
  }

  Future<void> _runScan() async {
    if (!await PermissionService.requestStoragePermission()) {
      if (!mounted) return;
      await _showPermissionDialog();
      return;
    }
    await _runImport(BookService.instance.scanLocal);
  }

  Future<void> _showPermissionDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.storagePermissionTitle),
        content: Text(l10n.storagePermissionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.openSettings),
          ),
        ],
      ),
    );
    if (open == true) await PermissionService.requestStoragePermission();
  }

  void _openBook(Book book) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ReaderPage(book: book)))
        .then((_) => _loadBooks());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildLibrary(context, l10n),
          const SettingsPage(),
        ],
      ),
      floatingActionButton: _tabIndex == 0 && !_selectionMode
          ? FloatingActionButton.extended(
              onPressed: _importing ? null : _showImportSheet,
              icon: _importing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add),
              label: Text(_importing ? l10n.importing : l10n.import),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: l10n.library,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }

  Widget _buildLibrary(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        AppBar(
          title: Text(_selectionMode
              ? l10n.selected.replaceAll('%count%', '${_selectedIds.length}')
              : l10n.appName),
          leading: _selectionMode
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _exitSelection,
                )
              : null,
          actions: [
            if (_selectionMode)
              IconButton(
                icon: Icon(_selectedIds.length == _visibleBooks.length &&
                        _visibleBooks.isNotEmpty
                    ? Icons.deselect
                    : Icons.select_all),
                tooltip: _selectedIds.length == _visibleBooks.length &&
                        _visibleBooks.isNotEmpty
                    ? l10n.deselectAll
                    : l10n.selectAll,
                onPressed: _toggleSelectAll,
              )
            else if (_books.isNotEmpty) ...[
              IconButton(
                icon: const Icon(Icons.select_all),
                tooltip: l10n.select,
                onPressed: () => setState(() => _selectionMode = true),
              ),
              IconButton(
                icon: const Icon(Icons.sort),
                tooltip: l10n.sortBy,
                onPressed: _showSortDialog,
              ),
            ],
          ],
        ),
        if (_books.isNotEmpty && !_selectionMode)
          SizedBox(
            height: 44,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: Theme.of(context).colorScheme.primary,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
              onTap: (i) => setState(() => _filterIndex = i),
              tabs: [
                Tab(text: l10n.all),
                Tab(text: l10n.favorites),
                Tab(text: l10n.recent),
              ],
            ),
          ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _visibleBooks.isEmpty
                  ? _EmptyLibrary(l10n: l10n)
                  : _buildGrid(l10n),
        ),
        if (_selectionMode) _buildSelectionBar(l10n),
      ],
    );
  }

  Widget _buildSelectionBar(AppLocalizations l10n) {
    final hasFav = _books
        .any((e) => _selectedIds.contains(e.book.id) && e.book.favorite);
    return Container(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton.icon(
            icon: const Icon(Icons.favorite_border),
            label: Text(hasFav ? l10n.removeFromFavorites : l10n.addToFavorites),
            onPressed: () => _favoriteSelected(!hasFav),
          ),
          TextButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.deleteSelected),
            onPressed: _selectedIds.isEmpty ? null : _deleteSelected,
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(AppLocalizations l10n) {
    final books = _visibleBooks;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 140,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final item = books[index];
        final selected = _selectedIds.contains(item.book.id);
        return _BookCard(
          item: item,
          selected: selected,
          selectionMode: _selectionMode,
          onTap: () {
            if (_selectionMode) {
              _toggleSelection(item.book.id!);
            } else {
              _openBook(item.book);
            }
          },
          onLongPress: () {
            if (!_selectionMode) {
              setState(() {
                _selectionMode = true;
                _selectedIds.add(item.book.id!);
              });
            } else {
              _toggleSelection(item.book.id!);
            }
          },
          onRefresh: _loadBooks,
        );
      },
    );
  }

  Future<void> _showSortDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(l10n.byTime),
              onTap: () => Navigator.pop(context, 'time'),
            ),
            ListTile(
              leading: const Icon(Icons.sort_by_alpha),
              title: Text(l10n.byName),
              onTap: () => Navigator.pop(context, 'name'),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    setState(() {
      if (choice == 'name') {
        _books.sort((a, b) =>
            a.book.title.toLowerCase().compareTo(b.book.title.toLowerCase()));
      } else {
        _books.sort(
            (a, b) => b.book.importedAt.compareTo(a.book.importedAt));
      }
    });
  }
}

class _EmptyLibrary extends StatelessWidget {
  final AppLocalizations l10n;

  const _EmptyLibrary({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_outlined, size: 72, color: scheme.outline),
          const SizedBox(height: 16),
          Text(l10n.noBooks,
              style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              l10n.noBooksHint,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: scheme.outline),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final BookWithMeta item;
  final bool selected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRefresh;

  const _BookCard({
    required this.item,
    this.selected = false,
    this.selectionMode = false,
    required this.onTap,
    required this.onLongPress,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final book = item.book;
    final percent = item.percent;
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              BookCover(book: book, width: double.infinity, height: 150),
              if (selectionMode)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      selected
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      size: 20,
                      color: selected ? Colors.white : Colors.white70,
                    ),
                  ),
                )
              else
                Positioned(
                  top: 6,
                  right: 6,
                  child: book.favorite
                      ? Icon(Icons.favorite,
                          size: 20,
                          color: theme.colorScheme.errorContainer)
                      : const SizedBox.shrink(),
                ),
              if (selectionMode && selected)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500),
          ),
          if (book.author.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 4),
          if (percent > 0)
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 3,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          const SizedBox(height: 3),
          Row(
            children: [
              Icon(Icons.schedule,
                  size: 11,
                  color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  _formatDuration(item.progress?.totalSeconds ?? 0),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDuration(int seconds) {
    if (seconds <= 0) return '--';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }
}
