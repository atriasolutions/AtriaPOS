import 'package:flutter/material.dart';

import 'atria_appearance_scope.dart';
import 'appearance_preference_store.dart';

class AtriaAppearanceController extends ChangeNotifier {
  AtriaAppearanceController(this._store);

  final AppearancePreferenceStore _store;
  ThemeMode _themeMode = ThemeMode.light;
  bool _loaded = false;

  ThemeMode get themeMode => _themeMode;

  bool get loaded => _loaded;

  Future<void> load() async {
    _themeMode = await _store.loadThemeMode();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == ThemeMode.system) {
      mode = ThemeMode.light;
    }
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _store.saveThemeMode(mode);
    notifyListeners();
  }

  static AtriaAppearanceController? maybeOf(BuildContext context) {
    return AtriaAppearanceScope.of(context)?.notifier;
  }

  static AtriaAppearanceController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'AtriaAppearanceScope not found');
    return controller!;
  }
}