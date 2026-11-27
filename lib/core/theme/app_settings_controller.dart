import 'package:flutter/material.dart';
import '../../features/settings/data/settings_repository.dart';

/// Persistent controller for ThemeMode (Light / Dark / System) and Locale (ar / en).
class AppSettingsController extends ChangeNotifier {
  AppSettingsController._();

  static final AppSettingsController instance = AppSettingsController._();

  static const String keyThemeMode = 'app_theme_mode';
  static const String keyLocale = 'app_locale';

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('ar');
  bool _loaded = false;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';
  bool get isLoaded => _loaded;

  /// Loads persisted theme mode and locale from SQLite `app_settings`.
  Future<void> load() async {
    try {
      final repo = SettingsRepository();
      final savedTheme = await repo.getAppSetting(keyThemeMode);
      final savedLocale = await repo.getAppSetting(keyLocale);

      if (savedTheme != null) {
        _themeMode = _parseThemeMode(savedTheme);
      }
      if (savedLocale != null && (savedLocale == 'ar' || savedLocale == 'en')) {
        _locale = Locale(savedLocale);
      }
    } catch (_) {
      // Safe fallback when database isn't initialized yet (e.g., widget tests)
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      await SettingsRepository().saveAppSetting(keyThemeMode, mode.name);
    } catch (_) {}
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale.languageCode == locale.languageCode) return;
    _locale = locale;
    notifyListeners();
    try {
      await SettingsRepository().saveAppSetting(keyLocale, locale.languageCode);
    } catch (_) {}
  }

  static ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
