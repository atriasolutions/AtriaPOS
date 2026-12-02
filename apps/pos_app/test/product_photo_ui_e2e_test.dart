import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/product_create_screen.dart';
import 'package:pos_app/screens/product_detail_screen.dart';
import 'package:pos_app/screens/sale_screen.dart';

import '../../../packages/core/test/support/test_image_bytes.dart';

void main() {
  Future<String> createProductWithPhoto(PosComposition composition) async {
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(
        username: 'usr_supervisor',
        pin: PosComposition.demoPin,
      ),
    );
  await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );
    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Yogurt con foto',
        salePriceClp: 990,
        initialStock: 6,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    await composition.productService.setProductPhoto(
      kDemoStoreId,
      productId,
      SetProductPhotoRequest(imageBytes: kTestPngBytes),
    );
    return productId;
  }

  testWidgets('SC-217-UI-01 ficha muestra imagen de producto', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    final productId = await createProductWithPhoto(composition);
    final listed = await composition.productService.listStoreProducts(kDemoStoreId);
    final product = (listed as ApiSuccess<ListStoreProductsResponse>)
        .data
        .items
        .singleWhere((p) => p.id == productId);

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          composition: composition,
          product: product,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(Key('product_photo_image_$productId')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('product_photo_pick_button')), findsOneWidget);
  });

  testWidgets('SC-217-UI-02 Vender muestra miniatura en búsqueda', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    final productId = await createProductWithPhoto(composition);

    await tester.pumpWidget(
      MaterialApp(home: SaleScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_search_field')),
      'Yogurt',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.byKey(Key('product_tile_$productId')), findsOneWidget);
    expect(
      find.byKey(Key('product_photo_image_$productId')),
      findsOneWidget,
    );
  });

  testWidgets('SC-217-UI-03 cajero no ve controles de foto en ficha',
      (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(
        username: 'usr_supervisor',
        pin: PosComposition.demoPin,
      ),
    );
    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 2,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    await composition.productService.setProductPhoto(
      kDemoStoreId,
      productId,
      SetProductPhotoRequest(imageBytes: kTestPngBytes),
    );
    final listed = await composition.productService.listStoreProducts(kDemoStoreId);
    final product = (listed as ApiSuccess<ListStoreProductsResponse>)
        .data
        .items
        .singleWhere((p) => p.id == productId);

    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_cajero', pin: PosComposition.demoPin),
    );
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          composition: composition,
          product: product,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_photo_pick_button')), findsNothing);
  });

  testWidgets('SC-217-UI-04 alta muestra sección foto tras crear', (tester) async {
    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(
        username: 'usr_supervisor',
        pin: PosComposition.demoPin,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_create_name_field')),
      'Aceite',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_price_field')),
      '2500',
    );
    await tester.ensureVisible(
      find.byKey(const Key('product_create_submit_button')),
    );
    await tester.tap(find.byKey(const Key('product_create_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_create_photo_section')), findsOneWidget);
    expect(find.byKey(const Key('product_photo_pick_button')), findsOneWidget);
  });
}