import 'package:core/api/api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/export/qr_labels_pdf.dart';

void main() {
  test('SC-081-01 genera PDF no vacío con QR', () async {
    final bytes = await buildQrLabelsPdfBytes([
      const ProductResponse(
        id: 'p1',
        name: 'Pan',
        salePriceClp: 500,
        stock: 3,
        qrPayload: 'atria://prod/p1',
      ),
    ]);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('SC-238-01 genera PDF con código de barras', () async {
    final bytes = await buildQrLabelsPdfBytes([
      const ProductResponse(
        id: 'p2',
        name: 'Yogurt',
        salePriceClp: 800,
        stock: 5,
        barcode: '7801234567894',
      ),
    ]);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('SC-238-02 QR y barcode en el mismo producto', () async {
    expect(
      productHasLabelData(
        const ProductResponse(
          id: 'p3',
          name: 'Mix',
          salePriceClp: 1000,
          stock: 1,
          barcode: '12345',
          qrPayload: 'atria://prod/p3',
        ),
      ),
      isTrue,
    );
    final bytes = await buildQrLabelsPdfBytes([
      const ProductResponse(
        id: 'p3',
        name: 'Mix',
        salePriceClp: 1000,
        stock: 1,
        barcode: '12345',
        qrPayload: 'atria://prod/p3',
      ),
    ]);
    expect(bytes, isNotEmpty);
  });

  test('SC-238-03 omite productos sin QR ni barcode', () async {
    expect(
      productHasLabelData(
        const ProductResponse(
          id: 'p4',
          name: 'Vacío',
          salePriceClp: 100,
          stock: 0,
        ),
      ),
      isFalse,
    );
    final bytes = await buildQrLabelsPdfBytes([
      const ProductResponse(
        id: 'p4',
        name: 'Vacío',
        salePriceClp: 100,
        stock: 0,
      ),
    ]);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}