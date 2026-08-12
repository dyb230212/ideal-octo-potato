import 'package:flutter/widgets.dart';

class AppLocalizations {
  final Locale locale;
  final Map<String, String> _strings;

  AppLocalizations(this.locale, this._strings);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  String tr(String key) => _strings[key] ?? key;

  String get appName => tr('appName');
  String get library => tr('library');
  String get settings => tr('settings');
  String get import => tr('import');
  String get scan => tr('scan');
  String get scanFromDir => tr('scanFromDir');
  String get all => tr('all');
  String get favorites => tr('favorites');
  String get recent => tr('recent');
  String get reading => tr('reading');
  String get noBooks => tr('noBooks');
  String get noBooksHint => tr('noBooksHint');
  String get favorite => tr('favorite');
  String get bookmark => tr('bookmark');
  String get tableOfContents => tr('tableOfContents');
  String get search => tr('search');
  String get searchInBook => tr('searchInBook');
  String get searchPlaceholder => tr('searchPlaceholder');
  String get noResults => tr('noResults');
  String get readingTime => tr('readingTime');
  String get thisSession => tr('thisSession');
  String get progress => tr('progress');
  String get delete => tr('delete');
  String get cancel => tr('cancel');
  String get ok => tr('ok');
  String get confirm => tr('confirm');
  String get deleteBookConfirm => tr('deleteBookConfirm');
  String get bookmarks => tr('bookmarks');
  String get addBookmark => tr('addBookmark');
  String get noBookmarks => tr('noBookmarks');
  String get bookmarkAdded => tr('bookmarkAdded');
  String get fontSize => tr('fontSize');
  String get lineHeight => tr('lineHeight');
  String get paragraphSpacing => tr('paragraphSpacing');
  String get letterSpacing => tr('letterSpacing');
  String get pageMargin => tr('pageMargin');
  String get background => tr('background');
  String get customColor => tr('customColor');
  String get fontFamily => tr('fontFamily');
  String get systemFont => tr('systemFont');
  String get themeMode => tr('themeMode');
  String get lightMode => tr('lightMode');
  String get darkMode => tr('darkMode');
  String get systemMode => tr('systemMode');
  String get language => tr('language');
  String get chinese => tr('chinese');
  String get english => tr('english');
  String get pageTurnMode => tr('pageTurnMode');
  String get slideMode => tr('slideMode');
  String get scrollMode => tr('scrollMode');
  String get statusBar => tr('statusBar');
  String get statusBarHint => tr('statusBarHint');
  String get white => tr('white');
  String get sepia => tr('sepia');
  String get green => tr('green');
  String get dark => tr('dark');
  String get storagePermissionTitle => tr('storagePermissionTitle');
  String get storagePermissionBody => tr('storagePermissionBody');
  String get openSettings => tr('openSettings');
  String get importing => tr('importing');
  String get importingHint => tr('importingHint');
  String get parsingBook => tr('parsingBook');
  String get importDone => tr('importDone');
  String get noPermission => tr('noPermission');
  String get openFailed => tr('openFailed');
  String get unsupported => tr('unsupported');
  String get continueReading => tr('continueReading');
  String get newReading => tr('newReading');
  String get libraryUpdated => tr('libraryUpdated');
  String get scanning => tr('scanning');
  String get chapters => tr('chapters');
  String get percentage => tr('percentage');
  String get cover => tr('cover');
  String get defaultCover => tr('defaultCover');
  String get readingSettings => tr('readingSettings');
  String get general => tr('general');
  String get about => tr('about');
  String get aboutText => tr('aboutText');
  String get chapter => tr('chapter');
  String get selectChapter => tr('selectChapter');
  String get searchResult => tr('searchResult');
  String get importSelect => tr('importSelect');
  String get permissionDenied => tr('permissionDenied');
  String get noTime => tr('noTime');
  String get seconds => tr('seconds');
  String get minutes => tr('minutes');
  String get hours => tr('hours');
  String get close => tr('close');
  String get previousChapter => tr('previousChapter');
  String get nextChapter => tr('nextChapter');
  String get clear => tr('clear');
  String get sortBy => tr('sortBy');
  String get byTime => tr('byTime');
  String get byName => tr('byName');
  String get tapToPreview => tr('tapToPreview');
  String get select => tr('select');
  String get cancelSelect => tr('cancelSelect');
  String get selectAll => tr('selectAll');
  String get deselectAll => tr('deselectAll');
  String get selected => tr('selected');
  String get addToFavorites => tr('addToFavorites');
  String get removeFromFavorites => tr('removeFromFavorites');
  String get deleteSelected => tr('deleteSelected');
  String get deleteSelectedConfirm => tr('deleteSelectedConfirm');

  static const List<String> supportedLocales = ['zh', 'en'];
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final map = locale.languageCode == 'en' ? _en : _zh;
    return AppLocalizations(locale, map);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;

  static const Map<String, String> _zh = {
    'appName': '悦读',
    'library': '书架',
    'settings': '设置',
    'import': '导入书籍',
    'scan': '扫描本地',
    'scanFromDir': '选择文件夹',
    'all': '全部',
    'favorites': '收藏',
    'recent': '最近',
    'reading': '阅读',
    'noBooks': '书架空空如也',
    'noBooksHint': '点击下方按钮导入本地书籍，或将手机中的书籍扫描入库',
    'favorite': '收藏',
    'bookmark': '书签',
    'tableOfContents': '目录',
    'search': '搜索',
    'searchInBook': '书中搜索',
    'searchPlaceholder': '输入要搜索的内容',
    'noResults': '未找到相关内容',
    'readingTime': '阅读时长',
    'thisSession': '本次阅读',
    'progress': '阅读进度',
    'delete': '删除',
    'cancel': '取消',
    'ok': '确定',
    'confirm': '确认',
    'deleteBookConfirm': '确定删除这本书吗？本地文件与阅读记录将一并删除。',
    'bookmarks': '书签',
    'addBookmark': '添加书签',
    'noBookmarks': '暂无书签',
    'bookmarkAdded': '已添加书签',
    'fontSize': '字体大小',
    'lineHeight': '行距',
    'paragraphSpacing': '段距',
    'letterSpacing': '字距',
    'pageMargin': '页边距',
    'background': '阅读背景',
    'customColor': '自定义颜色',
    'fontFamily': '字体',
    'systemFont': '系统默认',
    'themeMode': '主题模式',
    'lightMode': '浅色',
    'darkMode': '深色',
    'systemMode': '跟随系统',
    'language': '界面语言',
    'chinese': '中文',
    'english': 'English',
    'pageTurnMode': '翻页模式',
    'slideMode': '平移',
    'scrollMode': '滚动',
    'statusBar': '页码显示',
    'statusBarHint': '在右下角显示已读/全部页码',
    'white': '纯白',
    'sepia': '米黄',
    'green': '护眼绿',
    'dark': '深黑',
    'storagePermissionTitle': '需要存储权限',
    'storagePermissionBody': '扫描本地书籍需要访问手机存储的权限，请在系统设置中允许访问所有文件，或在设置完成后重新扫描。',
    'openSettings': '去设置',
    'importing': '正在导入',
    'importingHint': '正在复制书籍文件…',
    'parsingBook': '正在解析书籍…',
    'importDone': '导入完成',
    'noPermission': '未获得存储权限',
    'openFailed': '打开书籍失败',
    'unsupported': '不支持的书籍格式',
    'continueReading': '继续阅读',
    'newReading': '开始阅读',
    'libraryUpdated': '已导入 %count% 本书',
    'scanning': '正在扫描本地书籍…',
    'chapters': '章节',
    'percentage': '进度',
    'cover': '封面',
    'defaultCover': '默认封面',
    'readingSettings': '阅读设置',
    'general': '通用',
    'about': '关于',
    'aboutText': '悦读是一款完全离线的本地电子书阅读器，支持 PDF / TXT / EPUB / AZW3 / MOBI 格式，所有书籍与阅读数据均保存在您的设备上。',
    'chapter': '章节',
    'selectChapter': '选择章节',
    'searchResult': '搜索结果',
    'importSelect': '选择书籍文件导入',
    'permissionDenied': '权限被拒绝',
    'noTime': '暂无阅读时长',
    'seconds': '秒',
    'minutes': '分钟',
    'hours': '小时',
    'close': '关闭',
    'previousChapter': '上一章',
    'nextChapter': '下一章',
    'clear': '清空',
    'sortBy': '排序方式',
    'byTime': '按导入时间',
    'byName': '按书名',
    'tapToPreview': '点击预览',
    'select': '选择',
    'cancelSelect': '取消',
    'selectAll': '全选',
    'deselectAll': '取消全选',
    'selected': '已选 %count% 项',
    'addToFavorites': '加入收藏',
    'removeFromFavorites': '取消收藏',
    'deleteSelected': '删除所选',
    'deleteSelectedConfirm': '确定删除选中的 %count% 本书吗？本地文件与阅读记录将一并删除。',
  };

  static const Map<String, String> _en = {
    'appName': 'YueDu',
    'library': 'Library',
    'settings': 'Settings',
    'import': 'Import',
    'scan': 'Scan Local',
    'scanFromDir': 'Choose Folder',
    'all': 'All',
    'favorites': 'Favorites',
    'recent': 'Recent',
    'reading': 'Reading',
    'noBooks': 'Your library is empty',
    'noBooksHint': 'Tap the button below to import local books, or scan your device for books',
    'favorite': 'Favorite',
    'bookmark': 'Bookmark',
    'tableOfContents': 'Contents',
    'search': 'Search',
    'searchInBook': 'Search in book',
    'searchPlaceholder': 'Type what to search',
    'noResults': 'No results found',
    'readingTime': 'Reading time',
    'thisSession': 'This session',
    'progress': 'Progress',
    'delete': 'Delete',
    'cancel': 'Cancel',
    'ok': 'OK',
    'confirm': 'Confirm',
    'deleteBookConfirm': 'Delete this book? Local file and reading records will be removed.',
    'bookmarks': 'Bookmarks',
    'addBookmark': 'Add bookmark',
    'noBookmarks': 'No bookmarks yet',
    'bookmarkAdded': 'Bookmark added',
    'fontSize': 'Font size',
    'lineHeight': 'Line height',
    'paragraphSpacing': 'Paragraph spacing',
    'letterSpacing': 'Letter spacing',
    'pageMargin': 'Page margin',
    'background': 'Background',
    'customColor': 'Custom color',
    'fontFamily': 'Font',
    'systemFont': 'System default',
    'themeMode': 'Theme mode',
    'lightMode': 'Light',
    'darkMode': 'Dark',
    'systemMode': 'System',
    'language': 'Language',
    'chinese': '中文',
    'english': 'English',
    'pageTurnMode': 'Page turn mode',
    'slideMode': 'Slide',
    'scrollMode': 'Scroll',
    'statusBar': 'Page indicator',
    'statusBarHint': 'Show current/total page at bottom right',
    'white': 'White',
    'sepia': 'Sepia',
    'green': 'Eye-care',
    'dark': 'Black',
    'storagePermissionTitle': 'Storage permission needed',
    'storagePermissionBody': 'Scanning local books requires storage access. Please allow all-files access in system settings, then scan again.',
    'openSettings': 'Open Settings',
    'importing': 'Importing',
    'importingHint': 'Copying book files…',
    'parsingBook': 'Parsing book…',
    'importDone': 'Import done',
    'noPermission': 'Storage permission not granted',
    'openFailed': 'Failed to open book',
    'unsupported': 'Unsupported book format',
    'continueReading': 'Continue reading',
    'newReading': 'Start reading',
    'libraryUpdated': '%count% books imported',
    'scanning': 'Scanning local books…',
    'chapters': 'Chapters',
    'percentage': 'Progress',
    'cover': 'Cover',
    'defaultCover': 'Default cover',
    'readingSettings': 'Reading settings',
    'general': 'General',
    'about': 'About',
    'aboutText': 'YueDu is a fully offline local ebook reader supporting PDF / TXT / EPUB / AZW3 / MOBI. All books and reading data stay on your device.',
    'chapter': 'Chapter',
    'selectChapter': 'Select chapter',
    'searchResult': 'Search results',
    'importSelect': 'Pick book files to import',
    'permissionDenied': 'Permission denied',
    'noTime': 'No reading time yet',
    'seconds': 's',
    'minutes': 'min',
    'hours': 'h',
    'close': 'Close',
    'previousChapter': 'Previous',
    'nextChapter': 'Next',
    'clear': 'Clear',
    'sortBy': 'Sort by',
    'byTime': 'Import time',
    'byName': 'Title',
    'tapToPreview': 'Tap to preview',
    'select': 'Select',
    'cancelSelect': 'Cancel',
    'selectAll': 'Select all',
    'deselectAll': 'Deselect all',
    'selected': '%count% selected',
    'addToFavorites': 'Add to favorites',
    'removeFromFavorites': 'Remove from favorites',
    'deleteSelected': 'Delete selected',
    'deleteSelectedConfirm': 'Delete the %count% selected books? Local files and reading records will be removed.',
  };
}
