import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'options_navigation_helpers.dart';

/// Cajero puede abrir Opciones (sesión); no debe ver ítems de supervisión.
Future<void> assertCajeroRestrictedOptionsMenu(WidgetTester tester) async {
  expect(find.byKey(const Key('operation_menu_button')), findsOneWidget);
  await openSaleOptionsScreen(tester);
  expect(find.byKey(const Key('operation_menu_product')), findsNothing);
  expect(find.byKey(const Key('operation_menu_stock_receipt')), findsNothing);
  expect(find.byKey(const Key('operation_menu_stock_insights')), findsNothing);
  expect(find.byKey(const Key('operation_menu_inventory_close')), findsNothing);
  expect(find.byKey(const Key('operation_menu_sales')), findsNothing);
}