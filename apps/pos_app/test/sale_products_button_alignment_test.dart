import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sale_screen.dart';
import 'package:pos_app/theme/appearance_preference_store.dart';
import 'package:pos_app/theme/atria_appearance_controller.dart';

import 'appearance_test_harness.dart';
import 'wide_viewport.dart';

void main() {
  testWidgets('PRODUCTOS alinea su borde derecho con la esquina del panel',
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

    final appearance = AtriaAppearanceController(
      MemoryAppearancePreferenceStore(),
    );
    await appearance.load();

    await tester.pumpWidget(
      pumpAtriaThemedApp(
        appearanceController: appearance,
        home: SaleScreen(composition: composition),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final products = tester.getRect(find.byKey(const Key('sale_top_products')));
    final panel = tester.getRect(find.byKey(const Key('sale_catalog_panel')));
    expect(
      (products.right - panel.right).abs(),
      lessThan(2.0),
      reason: 'PRODUCTOS.right=${products.right} panel.right=${panel.right}',
    );
  });
}