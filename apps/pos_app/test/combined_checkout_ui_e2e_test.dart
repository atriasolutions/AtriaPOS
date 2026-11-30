import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sale_screen.dart';

import 'checkout_test_helpers.dart';
import 'wide_viewport.dart';

Future<void> _prepareSale(
  WidgetTester tester,
  PosComposition composition, {
  int salePriceClp = 10000,
}) async {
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
  final created = await composition.productService.createProduct(
    kDemoStoreId,
    CreateProductRequest(
      name: 'Combo',
      salePriceClp: salePriceClp,
      initialStock: 5,
    ),
  );
  final productId = (created as ApiSuccess<ProductResponse>).data.id;

  await tester.pumpWidget(
    MaterialApp(home: SaleScreen(composition: composition)),
  );
  await tester.pumpAndSettle();

  await tester.enterText(find.byKey(const Key('product_search_field')), 'Combo');
  await tester.tap(find.byKey(const Key('product_search_submit')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('product_tile_$productId')));
  await tester.pumpAndSettle();
}

Finder get _confirmButton => find.byKey(const Key('confirm_checkout_button'));

void main() {
  // SC-175-UI-02: resumen post-venta con líneas de pago (checkout_result_payments).
  testWidgets('SC-171-UI-01 boleta pago combinado', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await _prepareSale(tester, composition);
    await chooseCombinedCheckout(tester, cashClp: 6000);

    expect(tester.widget<FilledButton>(_confirmButton).onPressed, isNotNull);
    await tester.tap(_confirmButton);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('checkout_result_dialog')), findsOneWidget);
    expect(find.byKey(const Key('checkout_result_payments')), findsOneWidget);
  });

  testWidgets('SC-171-UI-02 factura pago combinado', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await _prepareSale(tester, composition);
    await fillInvoiceReceiver(tester);
    await chooseCombinedCheckout(tester, cashClp: 4000);

    await tester.tap(_confirmButton);
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byKey(const Key('checkout_result_dialog')), findsOneWidget);
    expect(find.byKey(const Key('checkout_result_payments')), findsOneWidget);
  });

  testWidgets('SC-171-UI-03 combinado solo efectivo con vuelto', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await _prepareSale(tester, composition);
    await tester.tap(find.text('Combinado'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('checkout_combined_cash_field')),
      '12000',
    );
    await tester.pumpAndSettle();

    await tester.tap(_confirmButton);
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byKey(const Key('checkout_result_dialog')), findsOneWidget);
    expect(find.textContaining('Vuelto:'), findsWidgets);
  });

  testWidgets('SC-171-UI-04 sin tarjeta no confirma con saldo pendiente', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await _prepareSale(tester, composition);
    await tester.tap(find.text('Combinado'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('checkout_combined_cash_field')),
      '4000',
    );
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(_confirmButton).onPressed, isNull);
  });

  testWidgets('SC-171-UI-05 muestra saldo pendiente', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await _prepareSale(tester, composition);
    await tester.tap(find.text('Combinado'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('checkout_combined_cash_field')),
      '4000',
    );
    await tester.pumpAndSettle();

    final label = tester.widget<Text>(
      find.byKey(const Key('checkout_pending_clp_label')),
    );
    expect(label.data, r'Saldo pendiente: $6000');
  });

  testWidgets('SC-171-UI-06 combinado con crédito por saldo', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await _prepareSale(tester, composition);
    await chooseCombinedCheckout(
      tester,
      cashClp: 3000,
      cardKey: const Key('checkout_card_credito'),
    );

    await tester.tap(_confirmButton);
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byKey(const Key('checkout_result_dialog')), findsOneWidget);
    expect(find.byKey(const Key('checkout_result_payments')), findsOneWidget);
  });
}