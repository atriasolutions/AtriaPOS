import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/theme/appearance_preference_store.dart';

void main() {
  test('MemoryAppearancePreferenceStore round-trip light and dark', () async {
    final store = MemoryAppearancePreferenceStore();
    expect(await store.loadThemeMode(), ThemeMode.light);

    await store.saveThemeMode(ThemeMode.dark);
    expect(await store.loadThemeMode(), ThemeMode.dark);

    await store.saveThemeMode(ThemeMode.light);
    expect(await store.loadThemeMode(), ThemeMode.light);
  });

  test('unknown stored value falls back to light', () async {
    final store = MemoryAppearancePreferenceStore(initialRaw: 'invalid');
    expect(await store.loadThemeMode(), ThemeMode.light);
  });
}