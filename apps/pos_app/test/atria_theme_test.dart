import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/theme/atria_theme.dart';

void main() {
  test('AtriaTheme.light uses light brightness', () {
    expect(AtriaTheme.light.colorScheme.brightness, Brightness.light);
  });

  test('AtriaTheme.dark uses dark brightness', () {
    expect(AtriaTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(
      AtriaTheme.dark.colorScheme.secondary,
      const Color(0xFFE67E22),
    );
  });

  test('input and card themes use scheme not hardcoded white', () {
    final dark = AtriaTheme.dark;
    final fill = dark.inputDecorationTheme.fillColor;
    expect(fill, isNot(Colors.white));
    expect(dark.cardTheme.shape, isA<RoundedRectangleBorder>());
    final side = (dark.cardTheme.shape as RoundedRectangleBorder).side;
    expect(side.color, isNot(Colors.grey));
  });
}