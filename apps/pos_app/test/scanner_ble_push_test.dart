import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/main.dart' as app;
import 'package:pos_app/theme/appearance_preference_store.dart';
import 'package:pos_app/scanner/scanner_ingress.dart';

import 'login_test_helpers.dart';
import 'pump_test_helpers.dart';

/// Separado de `scanner_ble_ui_test` para evitar interferencia de tickers entre casos.
void main() {
  testWidgets('SC-011-BLE-UI push agrega producto único al carro', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ingress = StreamScannerIngress();
    final composition = PosComposition.memory(scannerIngress: ingress);
    addTearDown(composition.close);
    addTearDown(ingress.dispose);
    addTearDown(() async => app.disposePosApp());

    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );
    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Yogur',
        salePriceClp: 700,
        initialStock: 5,
      ),
    );
    final payload = (created as ApiSuccess<ProductResponse>).data.qrPayload!;
    composition.sessionProvider.clear();

    await app.main(
      testComposition: composition,
      testAppearanceStore: MemoryAppearancePreferenceStore(),
    );
    await pumpUntilLoginReady(tester);

    await enterLoginViaUi(tester);

    await tester.tap(find.byKey(const Key('shift_open_button')));
    await settleIgnoringClock(tester);

    ingress.push(payload);
    await settleIgnoringClock(tester);

    expect(find.byKey(const Key('cart_total_label')), findsOneWidget);
expect(find.text('\$700'), findsOneWidget);
  });
}