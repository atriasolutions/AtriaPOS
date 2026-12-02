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

  @override
  Future<List<ProductLotSaleAllocation>> applySaleConsumptionFefo({
    required StoreId storeId,
    required ProductId productId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      throw const ValidationFailure('La cantidad vendida debe ser mayor a cero');
    }
    final lots = await listPositiveByProduct(storeId, productId);
    if (lots.isEmpty) return const [];

    final total = lots.fold<int>(0, (sum, l) => sum + l.quantity);
    if (total < quantity) {
      throw InsufficientStockFailure(
        'No hay stock por lote suficiente',
        details: {'productId': productId, 'lotStock': total},
      );
    }

    var remaining = quantity;
    final allocations = <ProductLotSaleAllocation>[];
    for (final lot in lots) {
      if (remaining <= 0) break;
      final take = remaining <= lot.quantity ? remaining : lot.quantity;
      remaining -= take;
      allocations.add(
        ProductLotSaleAllocation(
          lotRef: lot.lotRef,
          quantity: take,
          lotExpiry: lot.lotExpiry,
        ),
      );
      final nextQty = lot.quantity - take;
      await (_db.update(_db.productLotBalances)
            ..where(
              (t) =>
                  t.storeId.equals(storeId) &
                  t.productId.equals(productId) &
                  t.lotRef.equals(lot.lotRef),
            ))
          .write(ProductLotBalancesCompanion(quantity: Value(nextQty)));
    }
    return allocations;
  }
}