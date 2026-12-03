import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/scanner/scanner_ingress.dart';
import 'package:pos_app/screens/product_create_screen.dart';
import 'package:pos_app/screens/sale_screen.dart';

Future<void> _tapProductCreateSubmit(WidgetTester tester) async {
  final submit = find.byKey(const Key('product_create_submit_button'));
  await tester.ensureVisible(submit);
  await tester.tap(submit);
  await tester.pumpAndSettle();
}

Future<void> _enableBarcodeCatalog(PosComposition composition) async {
  await composition.authService.login(
    kDemoStoreId,
    const LoginRequest(username: 'usr_dueno', pin: PosComposition.demoPin),
  );
  final result = await composition.storeService.applyStoreOperationalPreset(
    kDemoStoreId,
    const ApplyStoreOperationalPresetRequest(presetId: 'negocio_barrio'),
  );
  expect(result, isA<ApiSuccess<StoreOperationalConfigResponse>>());
  await composition.authService.login(
    kDemoStoreId,
    const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
  );
}

void main() {
  testWidgets('SC-010-UI-01 crear producto y aparece en búsqueda', (tester) async {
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

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_create_name_field')),
      'Yogurt',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_price_field')),
      '1200',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_stock_field')),
      '5',
    );
    await _tapProductCreateSubmit(tester);

    expect(find.byKey(const Key('product_create_success_snackbar')), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: SaleScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_search_field')),
      'Yog',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Yogurt'), findsWidgets);
    expect(find.textContaining('\$1200'), findsWidgets);
  });

  testWidgets('SC-010-UI-02 cajero sin menú operación', (tester) async {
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

    await tester.pumpWidget(
      MaterialApp(home: SaleScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('operation_menu_button')), findsNothing);
    expect(find.byKey(const Key('operation_menu_product')), findsNothing);
  });

  testWidgets('SC-010-UI-03 precio cero rechazado en UI', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_create_name_field')),
      'Test',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_price_field')),
      '0',
    );
    await _tapProductCreateSubmit(tester);

    expect(
      find.text('Ingrese un precio de venta mayor a cero.'),
      findsOneWidget,
    );
  });

  testWidgets('SC-193-UI-01 barrio muestra banner y código primero', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await _enableBarcodeCatalog(composition);

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_create_barcode_banner')), findsOneWidget);
    expect(find.textContaining('Código de barras (obligatorio)'), findsOneWidget);

    final barcodeY = tester
        .getTopLeft(find.byKey(const Key('product_create_barcode_field')))
        .dy;
    final nameY =
        tester.getTopLeft(find.byKey(const Key('product_create_name_field'))).dy;
    expect(barcodeY, lessThan(nameY));
  });

  testWidgets('SC-193-UI-02 sin barcode bloquea en UI', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await _enableBarcodeCatalog(composition);

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_create_name_field')),
      'Galletas',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_price_field')),
      '500',
    );
    await _tapProductCreateSubmit(tester);

    expect(
      find.text('El código de barras es obligatorio en esta tienda.'),
      findsOneWidget,
    );
  });

  testWidgets('SC-194-UI-01 marca en alta y búsqueda Vender', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_create_name_field')),
      'Leche descremada',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_brand_field')),
      'Loncoleche',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_price_field')),
      '1100',
    );
    await _tapProductCreateSubmit(tester);

    final search = await composition.productService.searchProducts(
      kDemoStoreId,
      'loncol',
    );
    expect(search, isA<ApiSuccess<SearchProductsResponse>>());
    final items = (search as ApiSuccess<SearchProductsResponse>).data.items;
    expect(items, hasLength(1));
    expect(items.first.brand, 'Loncoleche');
  });

  testWidgets('SC-193-UI-03 escáner rellena código en perfil barrio', (tester) async {
    final ingress = StreamScannerIngress();
    addTearDown(ingress.dispose);
    final composition = PosComposition.memory(scannerIngress: ingress);
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await _enableBarcodeCatalog(composition);

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    ingress.push('7800998877665');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('7800998877665'), findsOneWidget);
    expect(find.byKey(const Key('product_create_scan_snackbar')), findsOneWidget);
  });

  testWidgets('SC-197-UI-01 alta con umbral stock bajo', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_create_name_field')),
      'Arroz 1kg',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_price_field')),
      '1800',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_stock_field')),
      '3',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_low_stock_threshold_field')),
      '15',
    );
    await tester.ensureVisible(
      find.byKey(const Key('product_create_submit_button')),
    );
    await tester.tap(find.byKey(const Key('product_create_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_create_success_snackbar')), findsOneWidget);

    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_cajero', pin: PosComposition.demoPin),
    );
    final alerts = await composition.productService.listLowStockAlerts(kDemoStoreId);
    expect(alerts, isA<ApiSuccess<LowStockAlertsResponse>>());
    final match = (alerts as ApiSuccess<LowStockAlertsResponse>).data.items
        .where((i) => i.name == 'Arroz 1kg');
    expect(match, hasLength(1));
    expect(match.single.lowStockThreshold, 15);
    expect(match.single.stock, 3);
  });

  testWidgets('SC-010-UI-QR-01 sin QR si desmarca casilla', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    final qrCheckbox = find.descendant(
      of: find.byKey(const Key('product_create_generate_qr_checkbox')),
      matching: find.byType(Checkbox),
    );
    await tester.ensureVisible(qrCheckbox);
    await tester.tap(qrCheckbox);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(qrCheckbox).value, isFalse);

    await tester.enterText(
      find.byKey(const Key('product_create_name_field')),
      'Sin codigo QR',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_price_field')),
      '500',
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await _tapProductCreateSubmit(tester);

    expect(find.byKey(const Key('product_create_success_snackbar')), findsOneWidget);
    expect(find.byKey(const Key('product_qr_image')), findsNothing);
  });
}