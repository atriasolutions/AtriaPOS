import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/product_create_screen.dart';
import 'package:pos_app/screens/sale_screen.dart';

import 'wide_viewport.dart';

void main() {
  testWidgets('SC-195-UI-01 categoría, alta y filtro Vender', (tester) async {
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

    final cat = await composition.productService.createStoreProductCategory(
      kDemoStoreId,
      const CreateStoreProductCategoryRequest(name: 'Bebidas'),
    );
    final catId =
        (cat as ApiSuccess<StoreProductCategoryItemResponse>).data.id;

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCreateScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('product_create_name_field')),
      'Agua mineral',
    );
    await tester.enterText(
      find.byKey(const Key('product_create_price_field')),
      '600',
    );
    await tester.tap(find.byKey(const Key('product_create_category_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bebidas').last);
    await tester.pumpAndSettle();
    final submit = find.byKey(const Key('product_create_submit_button'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('product_create_success_snackbar')), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: SaleScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('sale_category_filter_$catId')));
    await tester.pumpAndSettle();

    expect(find.text('Agua mineral'), findsWidgets);
  });
}