import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sale_screen.dart';

import 'checkout_test_helpers.dart';
import 'wide_viewport.dart';

Future<String> _createLowStockProduct(PosComposition composition) async {
  await composition.authService.login(
    kDemoStoreId,
    const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
  );
  await composition.ensureDemoSeller();
  final created = await composition.productService.createProduct(
    kDemoStoreId,
    const CreateProductRequest(
      name: 'AlertaStock',
      salePriceClp: 900,
      initialStock: 2,
    ),
  );
  return (created as ApiSuccess<ProductResponse>).data.id;
}

Future<void> _pumpSale(WidgetTester tester, PosComposition composition) async {
  await tester.pumpWidget(
    MaterialApp(home: SaleScreen(composition: composition)),
  );
  await tester.pumpAndSettle();
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find
        .byKey(const Key('sale_low_stock_alerts_button'))
        .evaluate()
        .isNotEmpty) {
      break;
    }
  }
}

void main() {
  testWidgets('SC-182-UI-01 badge stock bajo en Vender', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await _createLowStockProduct(composition);
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_cajero', pin: PosComposition.demoPin),
    );
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );

    await _pumpSale(tester, composition);

    expect(find.byKey(const Key('sale_low_stock_alerts_button')), findsOneWidget);
    expect(find.byKey(const Key('sale_low_stock_alerts_badge')), findsOneWidget);
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('SC-182-UI-02 abre lista de alertas', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );
    await _createLowStockProduct(composition);

    await _pumpSale(tester, composition);
    await tester.tap(find.byKey(const Key('sale_low_stock_alerts_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('low_stock_alerts_sheet')), findsOneWidget);
    expect(find.text('AlertaStock'), findsOneWidget);
    expect(find.textContaining('Stock 2'), findsOneWidget);
  });

  testWidgets('SC-182-UI-03 checkout muestra alerta en diálogo', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );
    await composition.ensureDemoSeller();
    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Margen',
        salePriceClp: 500,
        initialStock: 6,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_cajero', pin: PosComposition.demoPin),
    );
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );

    await _pumpSale(tester, composition);

    await tester.enterText(find.byKey(const Key('product_search_field')), 'Margen');
    await tester.tap(find.byKey(const Key('product_search_submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('product_tile_$productId')));
    await tester.pumpAndSettle();

    await enterCheckoutSellerCode(tester);
    await chooseCheckoutCash(tester, 500);
    await tester.tap(find.byKey(const Key('confirm_checkout_button')));
    await tester.pump();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byKey(const Key('checkout_result_dialog')).evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.byKey(Key('checkout_low_stock_alert_$productId')), findsOneWidget);
    expect(find.textContaining('quedan 5'), findsOneWidget);
  });

  testWidgets('SC-182-UI-04 chip bajo en búsqueda', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    final productId = await _createLowStockProduct(composition);
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_cajero', pin: PosComposition.demoPin),
    );
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );

    await _pumpSale(tester, composition);
    await tester.enterText(
      find.byKey(const Key('product_search_field')),
      'AlertaStock',
    );
    await tester.tap(find.byKey(const Key('product_search_submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(Key('product_low_stock_badge_$productId')), findsOneWidget);
  });
}