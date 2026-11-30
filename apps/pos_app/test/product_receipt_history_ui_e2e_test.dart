import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/product_stock_list_screen.dart';

void main() {
  testWidgets('SC-196-UI-01 ficha muestra última recepción', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
    );

    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Mermelada',
        salePriceClp: 1500,
        initialStock: 0,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;

    await composition.inventoryService.recordStockReceipt(
      kDemoStoreId,
      productId,
      const StockReceiptRequest(
        quantity: 12,
        guideRef: 'GD-FICHA',
        lotRef: 'LOT-A',
        lotExpiry: '2028-01-15T00:00:00.000Z',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductStockListScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('product_detail_button_$productId')));
    await tester.pumpAndSettle();

    expect(find.text('Últimas recepciones'), findsOneWidget);
    expect(find.textContaining('GD-FICHA'), findsWidgets);
    expect(find.textContaining('LOT-A'), findsWidgets);
  });
}