import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/restock_suggestions_screen.dart';

void main() {
  testWidgets('SC-232-UI-01 lista pedir X', (tester) async {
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
        name: 'Pan hallulla',
        salePriceClp: 500,
        initialStock: 2,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;

    await tester.pumpWidget(
      MaterialApp(
        home: RestockSuggestionsScreen(composition: composition),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('restock_suggestions_hint')), findsOneWidget);
    expect(find.byKey(Key('restock_row_$productId')), findsOneWidget);
    expect(find.text('Pedir 3'), findsOneWidget);
  });
}
