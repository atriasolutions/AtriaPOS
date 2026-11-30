import 'dart:convert';
import 'dart:io';

import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sales_export_screen.dart';

import 'wide_viewport.dart';

Future<void> _checkoutToday(
  PosComposition composition,
  String productId,
  int priceClp,
) async {
  final cart = await composition.saleService.createCart(kDemoStoreId);
  final cartId = (cart as ApiSuccess<CreateCartResponse>).data.cartId;
  await composition.saleService.addLine(
    kDemoStoreId,
    cartId,
    AddCartLineRequest(productId: productId, quantity: 1),
  );
  await composition.saleService.checkout(
    kDemoStoreId,
    cartId,
    CheckoutRequest(
      sellerCode: 'V01',
      payments: [CheckoutPaymentDto(method: 'EFECTIVO', amountClp: priceClp)],
      changeClp: 0,
    ),
  );
}

void main() {
  testWidgets('SC-180-UI-01 genera CSV y muestra ruta guardada', (tester) async {
    setWideSaleViewport(tester);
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
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );
    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'CsvExport',
        salePriceClp: 3200,
        initialStock: 5,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    await _checkoutToday(composition, productId, 3200);

    await tester.pumpWidget(
      MaterialApp(home: SalesExportScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sales_export_submit')));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find
          .byKey(const Key('sales_export_row_count'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }

    expect(find.byKey(const Key('sales_export_row_count')), findsOneWidget);
    expect(
      find.text('Última exportación: 1 ventas'),
      findsOneWidget,
    );
    final path = (tester
                .widget<Text>(find.byKey(const Key('sales_export_saved_path')))
                .data ??
            '')
        .trim();
    expect(path, isNotEmpty);
    expect(File(path).existsSync(), isTrue);
    final content = utf8.decode(File(path).readAsBytesSync());
    expect(content, contains('EFECTIVO:3200'));
  });

}