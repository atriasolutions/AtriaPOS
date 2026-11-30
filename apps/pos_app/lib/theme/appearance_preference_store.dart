import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kAppearanceThemeModeKey = 'atria_appearance_theme_mode';

/// Persistencia de `ThemeMode` en el dispositivo (claro/oscuro únicamente).
abstract class AppearancePreferenceStore {
  Future<ThemeMode> loadThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);
}

class SharedPreferencesAppearanceStore implements AppearancePreferenceStore {
  SharedPreferencesAppearanceStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPreferencesAppearanceStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesAppearanceStore(prefs);
  }

  @override
  Future<ThemeMode> loadThemeMode() async {
    final raw = _prefs.getString(kAppearanceThemeModeKey);
    return _decode(raw);
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    await _prefs.setString(kAppearanceThemeModeKey, _encode(mode));
  }
}

/// Fake en memoria para tests e integration_test.
class MemoryAppearancePreferenceStore implements AppearancePreferenceStore {
  MemoryAppearancePreferenceStore({String? initialRaw})
      : _raw = initialRaw;

  String? _raw;

  @override
  Future<ThemeMode> loadThemeMode() async => _decode(_raw);

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _raw = _encode(mode);
  }
}

String _encode(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.dark => 'dark',
    ThemeMode.light => 'light',
    ThemeMode.system => 'light',
  };
}

ThemeMode _decode(String? raw) {
  return switch (raw) {
    'dark' => ThemeMode.dark,
    'light' => ThemeMode.light,
  _ => ThemeMode.light,
  };
}