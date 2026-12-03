import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/product_margins_screen.dart';

void main() {
  testWidgets('SC-236-UI-01 reporte margen supervisor', (tester) async {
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
    await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Margen test',
        salePriceClp: 1000,
        costClp: 750,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductMarginsScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product_margins_hint')), findsOneWidget);
    expect(find.textContaining('Margen test'), findsOneWidget);
    expect(find.textContaining(r'$250'), findsWidgets);
  });
}