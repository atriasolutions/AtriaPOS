import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Completa selección de vendedor en el diálogo de cobro abierto.
Future<void> enterCheckoutSellerCode(
  WidgetTester tester, {
  String sellerCode = 'V01',
}) async {
  final field = find.byKey(const Key('checkout_seller_code_field'));
  if (field.evaluate().isEmpty) return;
  await tester.enterText(field, sellerCode);
  await tester.pumpAndSettle();
}

/// Modo combinado: efectivo parcial + tarjeta por el saldo.
Future<void> chooseCombinedCheckout(
  WidgetTester tester, {
  required int cashClp,
  Key cardKey = const Key('checkout_card_debito'),
}) async {
  await tester.tap(find.text('Combinado'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('checkout_combined_cash_field')),
    '$cashClp',
  );
  await tester.pumpAndSettle();
  final card = find.byKey(cardKey);
  if (card.evaluate().isNotEmpty) {
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();
  }
}

/// Completa receptor de factura en el panel de cobro (RUT + campos obligatorios).
Future<void> fillInvoiceReceiver(WidgetTester tester) async {
  await tester.tap(find.text('Factura'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('checkout_invoice_rut')),
    '123456785',
  );
  await tester.enterText(
    find.byKey(const Key('checkout_invoice_business_name')),
    'Cliente SpA',
  );
  Future<void> fill(Key key, String value) async {
    final field = find.byKey(key);
    await tester.ensureVisible(field);
    await tester.enterText(field, value);
  }

  await fill(const Key('checkout_invoice_giro'), 'Abarrotes');
  await fill(const Key('checkout_invoice_email'), 'cliente@correo.cl');
  await fill(const Key('checkout_invoice_address'), 'Av. 1 100');
  await fill(const Key('checkout_invoice_city'), 'Santiago');
  await fill(const Key('checkout_invoice_commune'), 'Nunoa');
  await fill(const Key('checkout_invoice_phone'), '912345678');
  await tester.pumpAndSettle();
}

/// Elige efectivo e ingresa el monto recibido para habilitar Cobrar.
Future<void> chooseCheckoutCash(WidgetTester tester, int amountClp) async {
  final pay = find.byKey(const Key('checkout_pay_efectivo'));
  await tester.ensureVisible(pay);
  await tester.tap(pay);
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('checkout_cash_received')),
    '$amountClp',
  );
  await tester.pumpAndSettle();
}