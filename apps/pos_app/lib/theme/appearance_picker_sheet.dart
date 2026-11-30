import 'package:flutter/material.dart';

import 'atria_appearance_controller.dart';

Future<void> showAppearancePickerSheet(BuildContext context) {
  final controller = AtriaAppearanceController.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Apariencia',
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'En exteriores recomendamos el tema claro.',
                style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  return SegmentedButton<ThemeMode>(
                    key: const Key('appearance_mode_segment'),
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Claro'),
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Oscuro'),
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {controller.themeMode},
                    onSelectionChanged: (selection) {
                      controller.setThemeMode(selection.first);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}