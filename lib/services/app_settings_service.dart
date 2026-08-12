import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { system, light, dark }

enum PageTurnMode { curl, cover, slide, vertical, scroll, none }

extension PageTurnModeX on PageTurnMode {
  String get labelKey => switch (this) {
        PageTurnMode.curl => 'curlMode',
        PageTurnMode.cover => 'coverMode',
        PageTurnMode.slide => 'slideMode',
        PageTurnMode.vertical => 'verticalMode',
        PageTurnMode.scroll => 'scrollMode',
        PageTurnMode.none => 'noneMode',
      };
}

class ReaderSettings {
  final double fontSize;
  final double lineHeight;
  final double paragraphSpacing;
  final double letterSpacing;
  final double marginH;
  final double marginV;
  final int backgroundColor;
  final String fontFamily;
  final bool statusBarEnabled;

  const ReaderSettings({
    this.fontSize = 18,
    this.lineHeight = 1.6,
    this.paragraphSpacing = 8,
    this.letterSpacing = 0.2,
    this.marginH = 20,
    this.marginV = 24,
    this.backgroundColor = 0xFFFFFFFF,
    this.fontFamily = 'system',
    this.statusBarEnabled = true,
  });

  ReaderSettings copyWith({
    double? fontSize,
    double? lineHeight,
    double? paragraphSpacing,
    double? letterSpacing,
    double? marginH,
    double? marginV,
    int? backgroundColor,
    String? fontFamily,
    bool? statusBarEnabled,
  }) {
    return ReaderSettings(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      paragraphSpacing: paragraphSpacing ?? this.paragraphSpacing,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      marginH: marginH ?? this.marginH,
      marginV: marginV ?? this.marginV,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      fontFamily: fontFamily ?? this.fontFamily,
      statusBarEnabled: statusBarEnabled ?? this.statusBarEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fontSize': fontSize,
      'lineHeight': lineHeight,
      'paragraphSpacing': paragraphSpacing,
      'letterSpacing': letterSpacing,
      'marginH': marginH,
      'marginV': marginV,
      'backgroundColor': backgroundColor,
      'fontFamily': fontFamily,
      'statusBarEnabled': statusBarEnabled,
    };
  }

  factory ReaderSettings.fromJson(Map<String, dynamic> json) {
    return ReaderSettings(
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18,
      lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.6,
      paragraphSpacing: (json['paragraphSpacing'] as num?)?.toDouble() ?? 8,
      letterSpacing: (json['letterSpacing'] as num?)?.toDouble() ?? 0.2,
      marginH: (json['marginH'] as num?)?.toDouble() ?? 20,
      marginV: (json['marginV'] as num?)?.toDouble() ?? 24,
      backgroundColor: (json['backgroundColor'] as num?)?.toInt() ?? 0xFFFFFFFF,
      fontFamily: (json['fontFamily'] as String?) ?? 'system',
      statusBarEnabled: (json['statusBarEnabled'] as bool?) ?? true,
    );
  }

  static const Map<int, String> presetColors = {
    0xFFFFFFFF: 'white',
    0xFFF5E9D3: 'sepia',
    0xFFC7EDCC: 'green',
    0xFF111111: 'black',
  };
}

class AppSettingsService extends ChangeNotifier {
  AppSettingsService._();

  static final AppSettingsService instance = AppSettingsService._();

  static const _keyLocale = 'app_locale';
  static const _keyTheme = 'app_theme_mode';
  static const _keyReader = 'reader_settings';
  static const _keyTurnMode = 'page_turn_mode';

  AppThemeMode _themeMode = AppThemeMode.system;
  String _locale = 'zh';
  ReaderSettings _readerSettings = const ReaderSettings();
  PageTurnMode _turnMode = PageTurnMode.slide;

  AppThemeMode get themeMode => _themeMode;
  String get locale => _locale;
  ReaderSettings get readerSettings => _readerSettings;
  PageTurnMode get turnMode => _turnMode;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final locale = prefs.getString(_keyLocale);
    if (locale != null) _locale = locale;
    final theme = prefs.getString(_keyTheme);
    if (theme != null) {
      _themeMode = AppThemeMode.values.firstWhere(
        (e) => e.name == theme,
        orElse: () => AppThemeMode.system,
      );
    }
    final reader = prefs.getString(_keyReader);
    if (reader != null) {
      try {
        _readerSettings = ReaderSettings.fromJson(jsonDecode(reader));
      } catch (_) {}
    }
    final turn = prefs.getString(_keyTurnMode);
    if (turn != null) {
      final stored = turn == 'page' ? 'slide' : turn;
      _turnMode = PageTurnMode.values.firstWhere(
        (e) => e.name == stored,
        orElse: () => PageTurnMode.slide,
      );
    }
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTheme, mode.name);
    notifyListeners();
  }

  Future<void> setLocale(String locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLocale, locale);
    notifyListeners();
  }

  Future<void> updateReaderSettings(ReaderSettings settings) async {
    _readerSettings = settings;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyReader, jsonEncode(settings.toJson()));
    notifyListeners();
  }

  Future<void> setTurnMode(PageTurnMode mode) async {
    _turnMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTurnMode, mode.name);
    notifyListeners();
  }
}
