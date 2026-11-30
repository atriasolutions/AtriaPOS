import 'dart:io';

import 'package:core/app_database_paths.dart';
import 'package:core/atria_pos_core.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_shell.dart';
import 'di/pos_composition.dart';
import 'theme/appearance_preference_store.dart';
import 'theme/atria_appearance_controller.dart';
import 'theme/atria_appearance_scope.dart';
import 'theme/atria_theme.dart';

PosComposition? _composition;
AtriaAppearanceController? _appearanceController;

/// Punto de entrada. Pase [testComposition] y [testAppearanceStore] en tests.
Future<void> main({
  PosComposition? testComposition,
  AppearancePreferenceStore? testAppearanceStore,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  _composition = testComposition ?? await _openDefaultComposition();
  if (testComposition == null) {
    await _composition!.bootstrapClock();
  }
  final appearanceStore =
      testAppearanceStore ?? await _openAppearanceStore();
  _appearanceController = AtriaAppearanceController(appearanceStore);
  await _appearanceController!.load();
  runApp(
    PosApp(
      composition: _composition!,
      appearanceController: _appearanceController!,
      showStatusStrip: testComposition == null,
    ),
  );
}

Future<PosComposition> _openDefaultComposition() async {
  final dir = await getApplicationSupportDirectory();
  final dbPath = resolveSqlitePath(dir.path);
  return PosComposition.file(dbPath);
}

Future<AppearancePreferenceStore> _openAppearanceStore() async {
  try {
    return await SharedPreferencesAppearanceStore.open();
  } catch (_) {
    return MemoryAppearancePreferenceStore();
  }
}

class PosApp extends StatelessWidget {
  const PosApp({
    super.key,
    required this.composition,
    required this.appearanceController,
    this.showStatusStrip = true,
  });

  final PosComposition composition;
  final AtriaAppearanceController appearanceController;
  final bool showStatusStrip;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appearanceController,
      builder: (context, _) {
        return MaterialApp(
          title: kAppName,
          theme: AtriaTheme.light,
          darkTheme: AtriaTheme.dark,
          themeMode: appearanceController.themeMode,
          builder: (context, child) {
            return AtriaAppearanceScope(
              controller: appearanceController,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AppShell(
            composition: composition,
            showStatusStrip: showStatusStrip,
          ),
        );
      },
    );
  }
}

/// Cierra DB al terminar tests (integration_test).
Future<void> disposePosApp() async {
  await _composition?.close();
  _composition = null;
  _appearanceController = null;
}

/// Ruta temporal para integration_test en desktop.
Future<PosComposition> openTestComposition() async {
  final tempDir = await Directory.systemTemp.createTemp('atria_pos_test_');
  final dbPath = p.join(tempDir.path, 'test.sqlite');
  return PosComposition.file(dbPath);
}