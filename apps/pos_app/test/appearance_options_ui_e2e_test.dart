import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/login_screen.dart';
import 'package:pos_app/screens/sale_screen.dart';
import 'package:pos_app/theme/appearance_preference_store.dart';
import 'package:pos_app/theme/atria_appearance_controller.dart';

import 'appearance_test_harness.dart';
import 'options_navigation_helpers.dart';
import 'wide_viewport.dart';

Future<AtriaAppearanceController> _controller({
  AppearancePreferenceStore? store,
}) async {
  final c = AtriaAppearanceController(
    store ?? MemoryAppearancePreferenceStore(),
  );
  await c.load();
  return c;
}

void main() {
  testWidgets('SC-189-UI-01 arranque sin preferencia en claro', (tester) async {
    final appearance = await _controller();
    await tester.pumpWidget(
      pumpAtriaThemedApp(
        appearanceController: appearance,
        home: const Scaffold(body: Text('hola')),
      ),
    );
    expect(appearance.themeMode, ThemeMode.light);
    expect(themedBrightness(tester.element(find.text('hola'))), Brightness.light);
  });

  testWidgets('SC-189-UI-02 Opciones cambia a oscuro', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_cajero', pin: PosComposition.demoPin),
    );
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );

    final appearance = await _controller();
    await tester.pumpWidget(
      pumpAtriaThemedApp(
        appearanceController: appearance,
        home: SaleScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await openSaleOptionsScreen(tester);
    expect(find.byKey(const Key('options_appearance_tile')), findsOneWidget);

    await tester.tap(find.byKey(const Key('options_appearance_tile')));
    await tester.pumpAndSettle();

    final segment = find.byKey(const Key('appearance_mode_segment'));
    expect(segment, findsOneWidget);
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    expect(appearance.themeMode, ThemeMode.dark);
    expect(
      themedBrightness(tester.element(find.byKey(const Key('options_screen')))),
      Brightness.dark,
    );
  });

  testWidgets('SC-189-UI-04 Vender abre selector desde icono barra',
      (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_cajero', pin: PosComposition.demoPin),
    );
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );

    final appearance = await _controller();
    await tester.pumpWidget(
      pumpAtriaThemedApp(
        appearanceController: appearance,
        home: SaleScreen(composition: composition),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const Key('sale_appearance_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('sale_appearance_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('appearance_mode_segment')), findsOneWidget);
    await tester.tap(find.text('Oscuro'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(appearance.themeMode, ThemeMode.dark);
  });

  testWidgets('SC-189-UI-03 preferencia oscura persistida al arranque',
      (tester) async {
    final store = MemoryAppearancePreferenceStore(initialRaw: 'dark');
    final appearance = await _controller(store: store);

    await tester.pumpWidget(
      pumpAtriaThemedApp(
        appearanceController: appearance,
        home: const Scaffold(body: Text('persistido')),
      ),
    );

    expect(appearance.themeMode, ThemeMode.dark);
    expect(
      themedBrightness(tester.element(find.text('persistido'))),
      Brightness.dark,
    );
  });

  testWidgets('SC-189-UI-05 login abre selector de apariencia', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();

    final appearance = await _controller();
    await tester.pumpWidget(
      pumpAtriaThemedApp(
        appearanceController: appearance,
        home: LoginScreen(
          composition: composition,
          onLoggedIn: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_appearance_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('login_appearance_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('appearance_mode_segment')), findsOneWidget);
    await tester.tap(find.text('Oscuro'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(appearance.themeMode, ThemeMode.dark);
    expect(
      themedBrightness(tester.element(find.byKey(const Key('login_button')))),
      Brightness.dark,
    );
  });
}