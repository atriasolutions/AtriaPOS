import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sale_screen.dart';

import 'wide_viewport.dart';

Future<void> _enableTransbank(PosComposition composition) async {
  await composition.authService.login(
    kDemoStoreId,
    const LoginRequest(username: 'usr_dueno', pin: PosComposition.demoPin),
  );
  final patch = await composition.storeService.patchStoreOperationalConfig(
    kDemoStoreId,
    const PatchStoreOperationalConfigRequest(transbankEnabled: true),
  );
  expect(patch, isA<ApiSuccess<StoreOperationalConfigResponse>>());
}

Future<void> _prepareSale(WidgetTester tester, PosComposition composition) async {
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
    const CreateProductRequest(
      name: 'TerminalItem',
      salePriceClp: 3500,
      initialStock: 3,
    ),
  );
  final productId = (created as ApiSuccess<ProductResponse>).data.id;

  await tester.pumpWidget(
    MaterialApp(home: SaleScreen(composition: composition)),
  );
  await tester.pumpAndSettle();

  await tester.enterText(find.byKey(const Key('product_search_field')), 'TerminalItem');
  await tester.tap(find.byKey(const Key('product_search_submit')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('product_tile_$productId')));
  await tester.pumpAndSettle();
}

Future<void> _tapTerminalAndCobrar(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('checkout_pay_terminal')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('confirm_checkout_button')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('SC-186-UI-01 flag OFF oculta botón terminal', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await _prepareSale(tester, composition);
    expect(find.byKey(const Key('checkout_pay_terminal')), findsNothing);
  });

  testWidgets('SC-186-UI-02 cobro terminal y voucher en diálogo', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);

    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await _enableTransbank(composition);

    await _prepareSale(tester, composition);
    expect(find.byKey(const Key('checkout_pay_terminal')), findsOneWidget);

    await _tapTerminalAndCobrar(tester);

    expect(find.byKey(const Key('checkout_result_dialog')), findsOneWidget);
    expect(find.byKey(const Key('checkout_result_voucher')), findsOneWidget);
  });

  testWidgets('SC-186-UI-03 rechazo terminal no confirma venta', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory(
      paymentTerminalGateway: FakePaymentTerminalGateway(
        mode: FakePaymentTerminalMode.reject,
      ),
    );
    addTearDown(composition.close);

    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await _enableTransbank(composition);

    await _prepareSale(tester, composition);
    await _tapTerminalAndCobrar(tester);

    expect(find.byKey(const Key('checkout_result_dialog')), findsNothing);
    expect(find.byKey(const Key('checkout_terminal_error_snackbar')), findsOneWidget);
  });
}