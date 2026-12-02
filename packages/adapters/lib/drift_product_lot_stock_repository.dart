import 'package:core/atria_pos_core.dart';
import 'package:drift/drift.dart';

import 'src/database.dart';

class DriftProductLotStockRepository implements ProductLotStockRepository {
  DriftProductLotStockRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> applyReceiptIncrement({
    required StoreId storeId,
    required ProductId productId,
    required String lotRef,
    required int quantity,
    DateTime? lotExpiry,
  }) async {
    final query = _db.select(_db.productLotBalances)
      ..where(
        (t) =>
            t.storeId.equals(storeId) &
            t.productId.equals(productId) &
            t.lotRef.equals(lotRef),
      );
    final row = await query.getSingleOrNull();
    final expiryIso = lotExpiry?.toUtc().toIso8601String();
    if (row == null) {
      await _db.into(_db.productLotBalances).insert(
            ProductLotBalancesCompanion.insert(
              storeId: storeId,
              productId: productId,
              lotRef: lotRef,
              quantity: quantity,
              lotExpiry: Value(expiryIso),
            ),
          );
      return;
    }
    await (_db.update(_db.productLotBalances)
          ..where(
            (t) =>
                t.storeId.equals(storeId) &
                t.productId.equals(productId) &
                t.lotRef.equals(lotRef),
          ))
        .write(
      ProductLotBalancesCompanion(
        quantity: Value(row.quantity + quantity),
        lotExpiry: expiryIso == null
            ? const Value.absent()
            : Value(expiryIso),
      ),
    );
  }

  @override
  Future<List<ProductLotBalance>> listPositiveByProduct(
    StoreId storeId,
    ProductId productId,
  ) async {
    final rows = await (_db.select(_db.productLotBalances)
          ..where(
            (t) =>
                t.storeId.equals(storeId) &
                t.productId.equals(productId) &
                t.quantity.isBiggerThanValue(0),
          ))
        .get();
    final items = rows.map(_map).toList()
      ..sort(ProductLotBalance.compareFefo);
    return items;
  }

  ProductLotBalance _map(ProductLotBalanceRow row) => ProductLotBalance(
        storeId: row.storeId,
        productId: row.productId,
        lotRef: row.lotRef,
        quantity: row.quantity,
        lotExpiry: row.lotExpiry == null
            ? null
            : DateTime.tryParse(row.lotExpiry!)?.toUtc(),
      );
}