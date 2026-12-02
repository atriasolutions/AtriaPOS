import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sale_screen.dart';

void main() {
  testWidgets('SC-231-UI-01 hold y retomar carro', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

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
        initialStock: 10,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    await composition.shiftService.openShift(
      kDemoStoreId,
      const OpenShiftRequest(openingCashClp: 0),
    );

    await tester.pumpWidget(
      MaterialApp(home: SaleScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('product_search_field')), 'Pan');
    await tester.tap(find.byKey(const Key('product_search_submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('product_tile_$productId')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('hold_cart_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('hold_cart_label_field')),
      'Rompefila',
    );
    await tester.tap(find.byKey(const Key('hold_cart_confirm_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sale_cart_empty_state')), findsOneWidget);

    await tester.tap(find.byKey(const Key('resume_held_cart_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rompefila'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sale_cart_empty_state')), findsNothing);
    expect(find.text('Pan'), findsWidgets);
  });
}
