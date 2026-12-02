import '../../domain/domain.dart';

/// Subledger de stock por lote (SLICE-219).
abstract class ProductLotStockRepository {
  Future<void> applyReceiptIncrement({
    required StoreId storeId,
    required ProductId productId,
    required String lotRef,
    required int quantity,
    DateTime? lotExpiry,
  });

  Future<List<ProductLotBalance>> listPositiveByProduct(
    StoreId storeId,
    ProductId productId,
  );

  /// Descuenta en orden FEFO si hay saldos activos; lista vacía si no hay lotes.
  Future<List<ProductLotSaleAllocation>> applySaleConsumptionFefo({
    required StoreId storeId,
    required ProductId productId,
    required int quantity,
  });
}