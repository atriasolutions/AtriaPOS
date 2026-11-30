import 'package:flutter/material.dart';
import 'package:pos_app/theme/atria_appearance_controller.dart';
import 'package:pos_app/theme/atria_appearance_scope.dart';
import 'package:pos_app/theme/atria_theme.dart';

Widget pumpAtriaThemedApp({
  required AtriaAppearanceController appearanceController,
  required Widget home,
}) {
  return ListenableBuilder(
    listenable: appearanceController,
    builder: (context, _) {
      return MaterialApp(
        theme: AtriaTheme.light,
        darkTheme: AtriaTheme.dark,
        themeMode: appearanceController.themeMode,
        builder: (context, child) {
          return AtriaAppearanceScope(
            controller: appearanceController,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: home,
      );
    },
  );
}

Brightness themedBrightness(BuildContext context) {
  return Theme.of(context).colorScheme.brightness;
}