import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sale_screen.dart';

import 'checkout_test_helpers.dart';

Future<void> _addPanToCart(
  WidgetTester tester, {
  required String productId,
}) async {
  await tester.enterText(find.byKey(const Key('product_search_field')), 'Pan margen');
  await tester.tap(find.byKey(const Key('product_search_submit')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('product_tile_$productId')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('SC-237-UI-01 elige cliente habitual en factura', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.ensureDemoSeller();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );
    final seeded = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Pan margen',
        salePriceClp: 500,
        initialStock: 10,
      ),
    );
    final seededId = (seeded as ApiSuccess<ProductResponse>).data.id;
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

    await _addPanToCart(tester, productId: seededId);

    final facturaChoice = find.byKey(const Key('checkout_doc_factura'));
    await tester.ensureVisible(facturaChoice);
    await tester.tap(facturaChoice);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('checkout_invoice_rut')),
      '123456785',
    );
    await tester.enterText(
      find.byKey(const Key('checkout_invoice_business_name')),
      'Cliente habitual SA',
    );
    Future<void> fill(Key key, String value) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.enterText(find.byKey(key), value);
    }

    await fill(const Key('checkout_invoice_giro'), 'Comercio');
    await fill(const Key('checkout_invoice_email'), 'h@correo.cl');
    await fill(const Key('checkout_invoice_address'), 'Calle 2');
    await fill(const Key('checkout_invoice_city'), 'Santiago');
    await fill(const Key('checkout_invoice_commune'), 'Maipu');
    await fill(const Key('checkout_invoice_phone'), '912345678');
    await tester.pumpAndSettle();
    await chooseCheckoutCash(tester, 500);
    await tester.tap(find.byKey(const Key('confirm_checkout_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();

    final saved = await composition.saleService.listInvoiceCustomers(kDemoStoreId);
    expect(saved, isA<ApiSuccess<ListInvoiceCustomersResponse>>());
    expect(
      (saved as ApiSuccess<ListInvoiceCustomersResponse>).data.items,
      isNotEmpty,
    );

    await _addPanToCart(tester, productId: seededId);

    await tester.ensureVisible(facturaChoice);
    await tester.tap(facturaChoice);
    await tester.pumpAndSettle();
    if (find.byKey(const Key('checkout_invoice_customers_loading')).evaluate().isNotEmpty) {
      await tester.pumpAndSettle();
    }
    expect(
      find.byKey(const Key('checkout_invoice_customer_dropdown')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('checkout_invoice_customer_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Cliente habitual SA').last);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('checkout_invoice_business_name')),
      findsOneWidget,
    );
    final nameField = tester.widget<TextField>(
      find.byKey(const Key('checkout_invoice_business_name')),
    );
    expect(nameField.controller?.text, 'Cliente habitual SA');
  });
}