import 'dart:convert';

import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemorySaleRepository sales;
  late InMemorySessionProvider sessions;
  late ExportSalesCsv exportSales;

  setUp(() {
    sales = InMemorySaleRepository();
    sessions = InMemorySessionProvider.supervisor();
    exportSales = ExportSalesCsv(sales, sessions);
  });

  Future<void> seedSale({
    required DateTime createdAt,
    List<Payment>? payments,
    SaleInvoiceReceiver? invoiceReceiver,
    int dteDocumentType = DteDocumentType.boleta,
  }) async {
    await sales.save(
      Sale(
        id: 'sale_${createdAt.millisecondsSinceEpoch}',
        storeId: storeId,
        shiftId: 'sh1',
        cartId: 'cart1',
        lines: [
          SaleLine(
            productId: 'p1',
            productName: 'Item',
            quantity: 1,
            unitPriceClp: 10000,
          ),
        ],
        payments: payments ??
            [Payment.create(method: PaymentMethod.efectivo, amountClp: 10000)],
        totalClp: 10000,
        changeClp: 0,
        createdAt: createdAt,
        dteStatus: DteStatus.emitida,
        folio: 1001,
        dteDocumentType: dteDocumentType,
        invoiceReceiver: invoiceReceiver,
      ),
    );
  }

  test('SC-179-01 export una venta con columnas RF-062', () async {
    await seedSale(createdAt: DateTime.utc(2026, 11, 15, 14, 30));
    final result = await exportSales(
      ExportSalesCsvInput(
        storeId: storeId,
        fromLocal: DateTime(2026, 11, 15),
        toLocalInclusive: DateTime(2026, 11, 15),
      ),
    );
    expect(result.rowCount, 1);
    final text = utf8.decode(result.csvBytes);
    expect(text, contains('fecha_local'));
    expect(text, contains('sale_'));
    expect(text, contains('EFECTIVO:10000'));
    expect(text, contains(',1001,'));
  });

  test('SC-179-02 payment_summary combinado', () async {
    await seedSale(
      createdAt: DateTime.utc(2026, 11, 16, 10),
      payments: [
        Payment.create(method: PaymentMethod.efectivo, amountClp: 6000),
        Payment.create(method: PaymentMethod.debito, amountClp: 4000),
      ],
    );
    final result = await exportSales(
      ExportSalesCsvInput(
        storeId: storeId,
        fromLocal: DateTime(2026, 11, 16),
        toLocalInclusive: DateTime(2026, 11, 16),
      ),
    );
    final text = utf8.decode(result.csvBytes);
    expect(text, contains('EFECTIVO:6000;DEBITO:4000'));
  });

  test('SC-179-03 rango mayor a 31 días', () async {
    expect(
      () => exportSales(
        ExportSalesCsvInput(
          storeId: storeId,
          fromLocal: DateTime(2026, 11, 1),
          toLocalInclusive: DateTime(2026, 12, 5),
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-179-04 cajero sin permiso', () async {
    sessions.setSession(
      AuthSession(
        userId: 'usr_cajero',
        role: UserRole.cajero,
        expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
      ),
    );
    expect(
      () => exportSales(
        ExportSalesCsvInput(
          storeId: storeId,
          fromLocal: DateTime(2026, 11, 1),
          toLocalInclusive: DateTime(2026, 11, 1),
        ),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });

  test('SC-179-05 columna rut_receptor opcional', () async {
    await seedSale(
      createdAt: DateTime.utc(2026, 11, 17, 12),
      dteDocumentType: DteDocumentType.factura,
      invoiceReceiver: const SaleInvoiceReceiver(
        rut: '12345678-5',
        businessName: 'Cliente',
        giro: 'Giro',
        email: 'a@b.cl',
        address: 'Dir',
        city: 'Stgo',
        commune: 'Stgo',
        phone: '9',
      ),
    );
    final result = await exportSales(
      ExportSalesCsvInput(
        storeId: storeId,
        fromLocal: DateTime(2026, 11, 17),
        toLocalInclusive: DateTime(2026, 11, 17),
        includeInvoiceRut: true,
      ),
    );
    final text = utf8.decode(result.csvBytes);
    expect(text, contains('rut_receptor'));
    expect(text, contains('12345678-5'));
  });
}