import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/main.dart' as app;
import 'package:pos_app/theme/appearance_preference_store.dart';

import 'checkout_test_helpers.dart';
import 'login_test_helpers.dart';
import 'pump_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'SC-080-ASSIST-UI-01/02 checkout muestra y copia sale_id para evidencia SII',
      (WidgetTester tester) async {
    String? clipboardText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall methodCall) async {
        if (methodCall.method == 'Clipboard.setData') {
          final args = methodCall.arguments as Map<dynamic, dynamic>;
          clipboardText = args['text'] as String?;
          return null;
        }
        if (methodCall.method == 'Clipboard.getData') {
          return clipboardText == null ? null : {'text': clipboardText};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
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
    final created = await composition.productService.createProduct(
      kDemoStoreId,
      const CreateProductRequest(
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 10,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    composition.sessionProvider.clear();

    await app.main(
      testComposition: composition,
      testAppearanceStore: MemoryAppearancePreferenceStore(),
    );
    await pumpUntilLoginReady(tester);

    await enterLoginViaUi(tester);

    await tester.tap(find.byKey(const Key('shift_open_button')));
    await settleIgnoringClock(tester);

    final searchField = find.byKey(const Key('product_search_field'));
    await tester.enterText(searchField, 'Pan');
    await tester.tap(find.byKey(const Key('product_search_submit')));
    await settleIgnoringClock(tester);

    final productTile = find.byKey(Key('product_tile_$productId'));
    await tester.tap(productTile);
    await settleIgnoringClock(tester);

    await enterCheckoutSellerCode(tester);
    await chooseCheckoutCash(tester, 500);
    await tester.tap(find.byKey(const Key('confirm_checkout_button')));
    await settleIgnoringClock(tester);

    expect(find.byKey(const Key('checkout_result_dialog')), findsOneWidget);
    final saleIdLabel = find.byKey(const Key('checkout_sale_id_label'));
    expect(saleIdLabel, findsOneWidget);

    final labelText = tester.widget<Text>(saleIdLabel).data!;
    expect(labelText, startsWith('Código de venta: '));
    final saleId = labelText.replaceFirst('Código de venta: ', '');
    expect(saleId.trim(), isNotEmpty);

    await tester.tap(find.byKey(const Key('checkout_copy_sale_id_button')));
    await tester.pump();

    expect(clipboardText, saleId);
    expect(
      find.byKey(const Key('checkout_sale_id_copied_snackbar')),
      findsOneWidget,
    );
    expect(
      find.text('Código de venta copiado al portapapeles.'),
      findsOneWidget,
    );
  });
}