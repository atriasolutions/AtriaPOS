import 'package:adapters/receipt/esc_pos_encoder.dart';
import 'package:core/domain/receipt_document.dart';
import 'package:test/test.dart';

void main() {
  test('SC-206-01 encodeReceiptEscPos incluye sale_id y total', () {
    final doc = ReceiptDocument(
      storeName: 'Tienda Test',
      saleId: 'sale-abc',
      createdAt: DateTime.parse('2026-12-01T12:00:00'),
      lines: const [
        ReceiptLine(
          productName: 'Pan',
          quantity: 2,
          lineTotalClp: 1000,
        ),
      ],
      totalClp: 1000,
      payments: const [
        ReceiptPaymentLine(label: 'efectivo', amountClp: 1000),
      ],
      changeClp: 0,
    );
    final bytes = encodeReceiptEscPos(doc);
    final asText = String.fromCharCodes(bytes.where((b) => b >= 32 && b < 127));
    expect(asText, contains('sale-abc'));
    expect(asText, contains('Tienda Test'));
    expect(asText, contains('Total: \$1000'));
    expect(bytes, containsAll([0x1D, 0x56, 0x00]));
  });
}