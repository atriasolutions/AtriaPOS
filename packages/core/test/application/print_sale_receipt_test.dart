import 'package:core/application/application.dart';
import 'package:core/application/fakes/fake_receipt_printer.dart';
import 'package:core/domain/domain.dart';
import 'package:core/application/in_memory_sale_repository.dart';
import 'package:test/test.dart';

void main() {
  test('SC-204-01 imprime comprobante con sale_id y líneas', () async {
    final sales = InMemorySaleRepository();
    final stores = InMemoryStoreRepository();
    final printer = FakeReceiptPrinter();
    const storeId = 'tienda_demo';
    await stores.save(
      Store(
        id: storeId,
        rut: '12.345.678-5',
        legalName: 'Almacén Demo',
        businessLine: 'Retail',
        taxConfig: const TaxConfig(),
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    final sale = Sale(
      id: 'sale_r8_01',
      storeId: storeId,
      shiftId: 'sh1',
      cartId: 'c1',
      lines: [
        SaleLine(
          productId: 'p1',
          productName: 'Pan',
          quantity: 2,
          unitPriceClp: 500,
        ),
      ],
      payments: [Payment(method: PaymentMethod.efectivo, amountClp: 1000)],
      totalClp: 1000,
      changeClp: 0,
      createdAt: DateTime.utc(2026, 12, 1, 15, 0),
    );
    await sales.save(sale);
    final printReceipt = PrintSaleReceipt(sales, stores, printer);
    final result = await printReceipt(
      PrintSaleReceiptInput(storeId: storeId, saleId: sale.id),
    );
    expect(result.ok, isTrue);
    expect(printer.lastDocument, isNotNull);
    expect(printer.lastDocument!.saleId, 'sale_r8_01');
    expect(printer.lastDocument!.lines.first.productName, 'Pan');
  });
}