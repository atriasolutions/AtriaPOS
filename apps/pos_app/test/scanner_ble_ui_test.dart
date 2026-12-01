import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/main.dart' as app;
import 'package:pos_app/theme/appearance_preference_store.dart';
import 'package:pos_app/scanner/ble_central_scanner_ingress.dart';
import 'package:pos_app/screens/sale_screen.dart';

import 'login_test_helpers.dart';
import 'pump_test_helpers.dart';

void main() {
  testWidgets('SC-011-BLE-UI-01 botón conectar muestra código', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ingress = BleCentralScannerIngress(enableRadio: false);
  final composition = PosComposition.memory(scannerIngress: ingress);
    addTearDown(composition.close);
    addTearDown(() async {
      await ingress.stop();
      ingress.dispose();
      await app.disposePosApp();
    });

    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    composition.sessionProvider.clear();

    await app.main(
      testComposition: composition,
      testAppearanceStore: MemoryAppearancePreferenceStore(),
    );
    await pumpUntilLoginReady(tester);

    await enterLoginViaUi(tester);

    await tester.tap(find.byKey(const Key('shift_open_button')));
    await settleIgnoringClock(tester);

    await tester.tap(find.byKey(const Key('scanner_connect_button')));
    await settleIgnoringClock(tester);

    expect(find.byKey(const Key('scanner_pairing_code')), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await settleIgnoringClock(tester);
  });

  testWidgets('SC-080-01 guía piloto BLE no aparece en Vender', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ingress = BleCentralScannerIngress(enableRadio: false);
    final composition = PosComposition.memory(scannerIngress: ingress);
    addTearDown(composition.close);
    addTearDown(() async {
      await ingress.stop();
      ingress.dispose();
    });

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

    await tester.pumpWidget(
      MaterialApp(home: SaleScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('scanner_pilot_guide')), findsNothing);
  });
}