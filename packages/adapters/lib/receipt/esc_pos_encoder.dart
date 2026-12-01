import 'dart:convert';

import 'package:core/domain/receipt_document.dart';

/// ESC/POS mínimo para comprobante de caja (58 mm).
List<int> encodeReceiptEscPos(ReceiptDocument doc) {
  final b = <int>[0x1B, 0x40]; // init
  void text(String line) {
    b.addAll(utf8.encode('$line\n'));
  }

  b.addAll([0x1B, 0x61, 0x01]); // center
  text(doc.storeName);
  b.addAll([0x1B, 0x61, 0x00]); // left
  text('Comprobante de caja');
  text('Venta: ${doc.saleId}');
  text('---');
  for (final line in doc.lines) {
    text('${line.productName} x${line.quantity}');
    text('  \$${line.lineTotalClp}');
  }
  text('---');
  text('Total: \$${doc.totalClp}');
  for (final p in doc.payments) {
    text('${p.label}: \$${p.amountClp}');
  }
  if (doc.changeClp > 0) {
    text('Vuelto: \$${doc.changeClp}');
  }
  text('');
  b.addAll([0x1D, 0x56, 0x00]); // cut
  return b;
}