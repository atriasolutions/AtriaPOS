import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';
import 'ports/stock_movement_repository.dart';

class ProductReceiptHistoryItem {
  const ProductReceiptHistoryItem({
    required this.movementId,
    required this.quantity,
    required this.receivedAt,
    this.guideRef,
    this.lotRef,
    this.lotExpiry,
  });

  final StockMovementId movementId;
  final int quantity;
  final DateTime receivedAt;
  final String? guideRef;
  final String? lotRef;
  final DateTime? lotExpiry;
}

/// Últimas recepciones de un SKU (solo lectura, RF-085 / SLICE-196).
class ListProductReceiptHistory {
  ListProductReceiptHistory(
    this._products,
    this._movements,
    this._sessions,
  );

  final ProductRepository _products;
  final StockMovementRepository _movements;
  final SessionProvider _sessions;

  static const defaultLimit = 5;

  Future<List<ProductReceiptHistoryItem>> call(
    StoreId storeId,
    ProductId productId, {
    int limit = defaultLimit,
  }) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.consultarStock,
    );
    final product = await _products.findById(storeId, productId);
    if (product == null) {
      throw const NotFoundFailure('Producto no encontrado');
    }

    final movements = await _movements.listByProduct(storeId, productId);
    final receipts = movements
        .where(
          (m) =>
              m.reason == StockAdjustmentReason.recepcion && m.delta > 0,
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return receipts.take(limit).map((m) {
      return ProductReceiptHistoryItem(
        movementId: m.id,
        quantity: m.delta,
        receivedAt: m.createdAt,
        guideRef: m.guideRef,
        lotRef: m.lotRef,
        lotExpiry: m.lotExpiry,
      );
    }).toList();
  }
}