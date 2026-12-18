import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import '../core/storage/key_value_store.dart';

class AppSettings extends ChangeNotifier {
  AppSettings({
    ThemeMode themeMode = ThemeMode.system,
    Locale locale = defaultLocale,
    bool localeChosen = false,
    bool fullscreen = false,
    bool systemNotifications = true,
    bool keepInTray = true,
    bool timerPanel = true,
    KeyValueStore? storage,
  }) : this._(storage, themeMode, locale, localeChosen, fullscreen, systemNotifications, keepInTray, timerPanel);

  AppSettings._(
    this._storage,
    this._themeMode,
    this._locale,
    this._localeChosen,
    this._fullscreen,
    this._systemNotifications,
    this._keepInTray,
    this._timerPanel,
  );

  static const defaultLocale = Locale('en');

  static const languages = <String, String>{
    'en': 'English',
    'uz': "O'zbekcha",
    'ru': 'Русский',
    'tr': 'Türkçe',
    'de': 'Deutsch',
    'fr': 'Français',
    'ar': 'العربية',
    'zh': '中文',
    'ja': '日本語',
    'ko': '한국어',
  };

  /// Saqlangan tanlov, bo'lmasa qurilma tili (qo'llansa), bo'lmasa inglizcha.
  factory AppSettings.restore(KeyValueStore storage, {String? deviceLanguage}) {
    final saved = storage.readJson(_key);
    final device = deviceLanguage ?? PlatformDispatcher.instance.locale.languageCode;
    final code = saved?['locale'] as String?;
    return AppSettings(
      storage: storage,
      themeMode: ThemeMode.values.where((m) => m.name == saved?['theme']).firstOrNull ?? ThemeMode.system,
      locale: languages.containsKey(code)
          ? Locale(code!)
          : languages.containsKey(device)
          ? Locale(device)
          : defaultLocale,
      localeChosen: saved?['localeChosen'] == true,
      fullscreen: saved?['fullscreen'] == true,
      systemNotifications: saved?['systemNotifications'] != false,
      keepInTray: saved?['keepInTray'] != false,
      timerPanel: saved?['timerPanel'] != false,
    );
  }

  static const _key = 'portfly.settings';

  final KeyValueStore? _storage;
  ThemeMode _themeMode;
  Locale _locale;
  bool _localeChosen;
  bool _fullscreen;
  bool _systemNotifications;
  bool _keepInTray;
  bool _timerPanel;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get localeChosen => _localeChosen;
  bool get fullscreen => _fullscreen;
  bool get systemNotifications => _systemNotifications;

  /// X bosilganda ilova yopilmaydi, soat yonidagi belgida qoladi.
  bool get keepInTray => _keepInTray;

  /// Timer yurganda hamma oynalar ustida turadigan kichik soat.
  bool get timerPanel => _timerPanel;

  bool get dark => switch (_themeMode) {
    ThemeMode.light => false,
    ThemeMode.dark => true,
    ThemeMode.system => PlatformDispatcher.instance.platformBrightness == Brightness.dark,
  };

  set themeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    _save();
  }

  set fullscreen(bool value) {
    if (value == _fullscreen) return;
    _fullscreen = value;
    _save();
  }

  set systemNotifications(bool value) {
    if (value == _systemNotifications) return;
    _systemNotifications = value;
    _save();
  }

  set keepInTray(bool value) {
    if (value == _keepInTray) return;
    _keepInTray = value;
    _save();
  }

  set timerPanel(bool value) {
    if (value == _timerPanel) return;
    _timerPanel = value;
    _save();
  }

  void toggleFullscreen() => fullscreen = !_fullscreen;

  void toggleTheme(Brightness current) => themeMode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;

  set locale(Locale value) {
    if (value == _locale) return;
    _locale = value;
    _localeChosen = true;
    _save();
  }

  void applyAccountLocale(String code) {
    if (!languages.containsKey(code) || code == _locale.languageCode) return;
    _locale = Locale(code);
    _save();
  }

  void clearLocaleChoice() {
    if (!_localeChosen) return;
    _localeChosen = false;
    _save();
  }

  void _save() {
    _storage?.writeJson(_key, {
      'theme': _themeMode.name,
      'locale': _locale.languageCode,
      'localeChosen': _localeChosen,
      'fullscreen': _fullscreen,
      'systemNotifications': _systemNotifications,
      'keepInTray': _keepInTray,
      'timerPanel': _timerPanel,
    });
    notifyListeners();
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const AppSettingsScope({super.key, required AppSettings settings, required super.child}) : super(notifier: settings);

  static AppSettings of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppSettingsScope>()!.notifier!;
}
