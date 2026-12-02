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
}