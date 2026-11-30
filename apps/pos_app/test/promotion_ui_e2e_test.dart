import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sale_screen.dart';

import 'checkout_test_helpers.dart';
import 'wide_viewport.dart';

Future<String> _preparePromoProduct(PosComposition composition) async {
  await composition.ensureDemoStore();
  await composition.ensureDemoUsers();
  await composition.authService.login(
    kDemoStoreId,
    const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
  );
  final created = await composition.productService.createProduct(
    kDemoStoreId,
    const CreateProductRequest(
      name: 'PromoShelf',
      salePriceClp: 1000,
      initialStock: 20,
    ),
  );
  switch (created) {
    case ApiSuccess<ProductResponse>(data: final data):
      return data.id;
    case ApiFailure<ProductResponse>(error: final e):
      throw TestFailure('No se pudo crear producto: ${e.message}');
  }
}

void main() {
  testWidgets('SC-178-UI-01 supervisor aplica 10 % y cobra', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    final productId = await _preparePromoProduct(composition);
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );

    await tester.pumpWidget(
      MaterialApp(home: SaleScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_search_field')),
      'PromoShelf',
    );
    await tester.tap(find.byKey(const Key('product_search_submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('product_tile_$productId')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w.key is Key &&
            (w.key as Key).toString().contains('cart_line_qty_plus_'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w.key is Key &&
            (w.key as Key).toString().contains('cart_line_promo_'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cart_line_promo_dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('promo_percent_chip_10')));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is Key &&
            (w.key as Key).toString().contains('cart_line_discount_'),
      ),
      findsOneWidget,
    );

    await chooseCheckoutCash(tester, 2000);
    await tester.tap(find.byKey(const Key('confirm_checkout_button')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('checkout_result_dialog')), findsOneWidget);
    expect(find.textContaining('Total: \$1800'), findsOneWidget);
  });

  testWidgets('SC-178-UI-02 cajero no ve botón promo', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    final productId = await _preparePromoProduct(composition);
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

    await tester.enterText(
      find.byKey(const Key('product_search_field')),
      'PromoShelf',
    );
    await tester.tap(find.byKey(const Key('product_search_submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('product_tile_$productId')));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is Key &&
            (w.key as Key).toString().contains('cart_line_promo_'),
      ),
      findsNothing,
    );
  });
}