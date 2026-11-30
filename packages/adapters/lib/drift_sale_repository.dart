import 'package:core/atria_pos_core.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'src/database.dart';

const _uuid = Uuid();

class DriftSaleRepository implements SaleRepository {
  DriftSaleRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> save(Sale sale) async {
    final existing = await findById(sale.storeId, sale.id);
    if (existing != null) {
      await (_db.update(_db.sales)..where((t) => t.id.equals(sale.id))).write(
        SalesCompanion(
          status: Value(sale.status.apiValue),
          dteStatus: Value(sale.dteStatus.apiValue),
          folio: Value(sale.folio),
          pdfUrl: Value(sale.pdfUrl),
          voidedAt: Value(sale.voidedAt?.toUtc().toIso8601String()),
          voidedByUserId: Value(sale.voidedByUserId),
        ),
      );
      return;
    }

    await _db.transaction(() async {
      await _db.into(_db.sales).insert(
            SalesCompanion.insert(
              id: sale.id,
              storeId: sale.storeId,
              shiftId: sale.shiftId,
              cartId: sale.cartId,
              totalClp: sale.totalClp,
              changeClp: sale.changeClp,
              createdAt: sale.createdAt.toUtc().toIso8601String(),
              status: Value(sale.status.apiValue),
              dteStatus: Value(sale.dteStatus.apiValue),
              folio: Value(sale.folio),
              pdfUrl: Value(sale.pdfUrl),
              confirmedByUserId: Value(sale.confirmedByUserId),
              sellerCode: Value(sale.sellerCode),
              voidedAt: Value(sale.voidedAt?.toUtc().toIso8601String()),
              voidedByUserId: Value(sale.voidedByUserId),
              dteDocumentType: Value(sale.dteDocumentType),
              invoiceReceiverRut: Value(sale.invoiceReceiver?.rut),
              invoiceReceiverName: Value(sale.invoiceReceiver?.businessName),
              invoiceReceiverGiro: Value(sale.invoiceReceiver?.giro),
              invoiceReceiverEmail: Value(sale.invoiceReceiver?.email),
              invoiceReceiverAddress: Value(sale.invoiceReceiver?.address),
              invoiceReceiverCity: Value(sale.invoiceReceiver?.city),
              invoiceReceiverCommune: Value(sale.invoiceReceiver?.commune),
              invoiceReceiverPhone: Value(sale.invoiceReceiver?.phone),
            ),
          );
      for (final line in sale.lines) {
        await _db.into(_db.saleLines).insert(
              SaleLinesCompanion.insert(
                id: _uuid.v4(),
                saleId: sale.id,
                productId: line.productId,
                productName: line.productName,
                quantity: line.quantity,
                unitPriceClp: line.unitPriceClp,
                discountClp: Value(line.discountClp),
                promoId: Value(line.promoId),
              ),
            );
      }
      for (final payment in sale.payments) {
        await _db.into(_db.payments).insert(
              PaymentsCompanion.insert(
                id: _uuid.v4(),
                saleId: sale.id,
                method: payment.method.apiValue,
                amountClp: payment.amountClp,
              ),
            );
      }
    });
  }

  @override
  Future<Sale?> findById(StoreId storeId, SaleId saleId) async {
    final row = await (_db.select(_db.sales)
          ..where((t) => t.id.equals(saleId) & t.storeId.equals(storeId)))
        .getSingleOrNull();
    if (row == null) return null;

    final lineRows = await (_db.select(_db.saleLines)
          ..where((t) => t.saleId.equals(saleId)))
        .get();
    final paymentRows = await (_db.select(_db.payments)
          ..where((t) => t.saleId.equals(saleId)))
        .get();

    return _mapSale(row, lineRows, paymentRows);
  }

  @override
  Future<List<Sale>> listByShift(StoreId storeId, ShiftId shiftId) async {
    final rows = await (_db.select(_db.sales)
          ..where(
            (t) => t.storeId.equals(storeId) & t.shiftId.equals(shiftId),
          ))
        .get();
    final sales = <Sale>[];
    for (final row in rows) {
      final lineRows = await (_db.select(_db.saleLines)
            ..where((t) => t.saleId.equals(row.id)))
          .get();
      final paymentRows = await (_db.select(_db.payments)
            ..where((t) => t.saleId.equals(row.id)))
          .get();
      sales.add(_mapSale(row, lineRows, paymentRows));
    }
    return sales;
  }

  @override
  Future<List<Sale>> listByStoreCreatedBetween(
    StoreId storeId,
    DateTime fromInclusive,
    DateTime toExclusive,
  ) async {
    final fromIso = fromInclusive.toUtc().toIso8601String();
    final toIso = toExclusive.toUtc().toIso8601String();
    final rows = await (_db.select(_db.sales)
          ..where(
            (t) =>
                t.storeId.equals(storeId) &
                t.createdAt.isBiggerOrEqualValue(fromIso) &
                t.createdAt.isSmallerThanValue(toIso),
          ))
        .get();
    final sales = <Sale>[];
    for (final row in rows) {
      final lineRows = await (_db.select(_db.saleLines)
            ..where((t) => t.saleId.equals(row.id)))
          .get();
      final paymentRows = await (_db.select(_db.payments)
            ..where((t) => t.saleId.equals(row.id)))
          .get();
      sales.add(_mapSale(row, lineRows, paymentRows));
    }
    return sales;
  }

  @override
  Future<List<Sale>> listVoidedInRange(
    StoreId storeId,
    DateTime fromInclusive,
    DateTime toExclusive,
  ) async {
    final fromIso = fromInclusive.toUtc().toIso8601String();
    final toIso = toExclusive.toUtc().toIso8601String();
    final rows = await (_db.select(_db.sales)
          ..where(
            (t) =>
                t.storeId.equals(storeId) &
                t.voidedAt.isNotNull() &
                t.voidedAt.isBiggerOrEqualValue(fromIso) &
                t.voidedAt.isSmallerThanValue(toIso),
          ))
        .get();
    final sales = <Sale>[];
    for (final row in rows) {
      final lineRows = await (_db.select(_db.saleLines)
            ..where((t) => t.saleId.equals(row.id)))
          .get();
      final paymentRows = await (_db.select(_db.payments)
            ..where((t) => t.saleId.equals(row.id)))
          .get();
      sales.add(_mapSale(row, lineRows, paymentRows));
    }
    return sales;
  }

  @override
  Future<List<ProductSalesRank>> topProductsByUnits(
    StoreId storeId,
    DateTime fromInclusive,
    DateTime toExclusive,
    int limit,
  ) async {
    final fromIso = fromInclusive.toUtc().toIso8601String();
    final toIso = toExclusive.toUtc().toIso8601String();
    final anulada = SaleStatus.anulada.apiValue;
    final rows = await _db.customSelect(
      '''
      SELECT sl.product_id AS product_id, SUM(sl.quantity) AS units_sold
      FROM sale_lines sl
      INNER JOIN sales s ON s.id = sl.sale_id
      WHERE s.store_id = ? AND s.created_at >= ? AND s.created_at < ?
        AND s.status != ?
      GROUP BY sl.product_id
      ORDER BY units_sold DESC
      LIMIT ?
      ''',
      variables: [
        Variable.withString(storeId),
        Variable.withString(fromIso),
        Variable.withString(toIso),
        Variable.withString(anulada),
        Variable.withInt(limit),
      ],
      readsFrom: {_db.sales, _db.saleLines},
    ).get();
    return rows
        .map(
          (row) => ProductSalesRank(
            productId: row.read<String>('product_id'),
            unitsSold: row.read<int>('units_sold'),
          ),
        )
        .toList();
  }

  Sale _mapSale(
    SaleRow row,
    List<SaleLineRow> lineRows,
    List<PaymentRow> paymentRows,
  ) =>
      Sale(
        id: row.id,
        storeId: row.storeId,
        shiftId: row.shiftId,
        cartId: row.cartId,
        lines: lineRows
            .map(
              (l) => SaleLine(
                productId: l.productId,
                productName: l.productName,
                quantity: l.quantity,
                unitPriceClp: l.unitPriceClp,
                discountClp: l.discountClp,
                promoId: l.promoId,
              ),
            )
            .toList(),
        payments: paymentRows
            .map(
              (p) => Payment(
                method: PaymentMethod.fromApi(p.method),
                amountClp: p.amountClp,
              ),
            )
            .toList(),
        totalClp: row.totalClp,
        changeClp: row.changeClp,
        createdAt: DateTime.parse(row.createdAt).toUtc(),
        status: SaleStatus.fromApi(row.status),
        dteStatus: DteStatus.fromApi(row.dteStatus),
        folio: row.folio,
        pdfUrl: row.pdfUrl,
        confirmedByUserId: row.confirmedByUserId,
        sellerCode: row.sellerCode,
        voidedAt: row.voidedAt == null
            ? null
            : DateTime.parse(row.voidedAt!).toUtc(),
        voidedByUserId: row.voidedByUserId,
        dteDocumentType: row.dteDocumentType,
        invoiceReceiver: row.invoiceReceiverRut == null ||
                row.invoiceReceiverName == null
            ? null
            : SaleInvoiceReceiver(
                rut: row.invoiceReceiverRut!,
                businessName: row.invoiceReceiverName!,
                giro: row.invoiceReceiverGiro ?? '',
                email: row.invoiceReceiverEmail ?? '',
                address: row.invoiceReceiverAddress ?? '',
                city: row.invoiceReceiverCity ?? '',
                commune: row.invoiceReceiverCommune ?? '',
                phone: row.invoiceReceiverPhone ?? '',
              ),
      );
}