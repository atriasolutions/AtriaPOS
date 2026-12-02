import '../domain/domain.dart';
import 'ports/product_lot_stock_repository.dart';

class InMemoryProductLotStockRepository implements ProductLotStockRepository {
  final _byKey = <String, ProductLotBalance>{};

  static String _key(StoreId storeId, ProductId productId, String lotRef) =>
      '$storeId|$productId|$lotRef';

  @override
  Future<void> applyReceiptIncrement({
    required StoreId storeId,
    required ProductId productId,
    required String lotRef,
    required int quantity,
    DateTime? lotExpiry,
  }) async {
    final key = _key(storeId, productId, lotRef);
    final existing = _byKey[key];
    if (existing == null) {
      _byKey[key] = ProductLotBalance(
        storeId: storeId,
        productId: productId,
        lotRef: lotRef,
        quantity: quantity,
        lotExpiry: lotExpiry,
      );
      return;
    }
    _byKey[key] = existing.withReceipt(quantity, lotExpiry: lotExpiry);
  }

  @override
  Future<List<ProductLotBalance>> listPositiveByProduct(
    StoreId storeId,
    ProductId productId,
  ) async {
    final items = _byKey.values
        .where(
          (b) =>
              b.storeId == storeId &&
              b.productId == productId &&
              b.quantity > 0,
        )
        .toList()
      ..sort(ProductLotBalance.compareFefo);
    return items;
  }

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
      final key = _key(storeId, productId, lot.lotRef);
      final next = lot.withConsumption(take);
      if (next.quantity == 0) {
        _byKey.remove(key);
      } else {
        _byKey[key] = next;
      }
    }
    return allocations;
  }
}