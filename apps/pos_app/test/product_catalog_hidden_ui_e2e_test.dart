import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/product_detail_screen.dart';
import 'package:pos_app/screens/product_stock_list_screen.dart';
import 'package:pos_app/screens/sale_screen.dart';

void main() {
  testWidgets('SC-212-UI-01 ocultar en ficha y no vender', (tester) async {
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
    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Galletas ocultas',
        salePriceClp: 600,
        initialStock: 4,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          composition: composition,
          product: (created as ApiSuccess<ProductResponse>).data,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_catalog_hidden_switch')), findsOneWidget);
    await tester.tap(find.byKey(const Key('product_catalog_hidden_switch')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ocultar'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_catalog_hidden_success')), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: SaleScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_search_field')),
      'Gallet',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Galletas ocultas'), findsNothing);

    final listed = await composition.productService.listStoreProducts(kDemoStoreId);
    final item = (listed as ApiSuccess<ListStoreProductsResponse>)
        .data
        .items
        .singleWhere((p) => p.id == productId);
    expect(item.catalogHidden, isTrue);
  });

  testWidgets('SC-212-UI-02 cajero no ve control de visibilidad', (tester) async {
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
        name: 'SKU test',
        salePriceClp: 100,
        initialStock: 1,
      ),
    );
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_cajero', pin: PosComposition.demoPin),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          composition: composition,
          product: (created as ApiSuccess<ProductResponse>).data,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_catalog_hidden_switch')), findsNothing);
  });

  testWidgets('SC-212-UI-03 lista marca producto oculto', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_dueno', pin: PosComposition.demoPin),
    );
    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Yogurt griego',
        salePriceClp: 900,
        initialStock: 2,
      ),
    );
    final product = (created as ApiSuccess<ProductResponse>).data;
    await composition.productService.setProductCatalogHidden(
      kDemoStoreId,
      product.id,
      const SetProductCatalogHiddenRequest(catalogHidden: true),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductStockListScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Oculto en Vender'), findsOneWidget);
    expect(find.textContaining('Yogurt griego'), findsOneWidget);
  });
}