import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_lot_stock_repository.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

/// Saldos vigentes por lote de un SKU, orden FEFO (SLICE-219).
class ListProductLotStock {
  ListProductLotStock(
    this._products,
    this._lotStock,
    this._sessions,
  );

  final ProductRepository _products;
  final ProductLotStockRepository _lotStock;
  final SessionProvider _sessions;

  Future<List<ProductLotBalance>> call(
    StoreId storeId,
    ProductId productId,
  ) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.consultarStock,
    );
    final product = await _products.findById(storeId, productId);
    if (product == null) {
      throw const NotFoundFailure('Producto no encontrado');
    }
    return _lotStock.listPositiveByProduct(storeId, productId);
  }
}