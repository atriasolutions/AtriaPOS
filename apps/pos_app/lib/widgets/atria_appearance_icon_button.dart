import 'package:flutter/material.dart';

import '../theme/appearance_picker_sheet.dart';
import '../theme/atria_appearance_controller.dart';

const double kAtriaAppearanceIconSize = 26;

/// Abre el selector de tema claro / oscuro / sistema (SC-189).
class AtriaAppearanceIconButton extends StatelessWidget {
  const AtriaAppearanceIconButton({
    super.key,
    required this.buttonKey,
    this.iconSize = kAtriaAppearanceIconSize,
  });

  final Key buttonKey;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final controller = AtriaAppearanceController.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final icon = switch (controller.themeMode) {
          ThemeMode.light => Icons.light_mode_outlined,
          ThemeMode.dark => Icons.dark_mode_outlined,
          ThemeMode.system => Icons.brightness_6_outlined,
        };
        return IconButton(
          key: buttonKey,
          tooltip: 'Apariencia',
          iconSize: iconSize,
          onPressed: () => showAppearancePickerSheet(context),
          icon: Icon(icon),
        );
      },
    );
  }
}