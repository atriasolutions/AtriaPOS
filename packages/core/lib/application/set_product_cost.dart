import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

class SetProductCostInput {
  const SetProductCostInput({
    required this.storeId,
    required this.productId,
    this.costClp,
  });

  final StoreId storeId;
  final ProductId productId;
  final int? costClp;
}

/// RF-061 — costo de catálogo (supervisor).
class SetProductCost {
  SetProductCost(this._products, this._sessions);

  final ProductRepository _products;
  final SessionProvider _sessions;

  Future<Product> call(SetProductCostInput input) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.configurarCatalogo,
    );
    final product = await _products.findById(input.storeId, input.productId);
    if (product == null) {
      throw NotFoundFailure(
        'Producto no encontrado',
        details: {'productId': input.productId},
      );
    }
    final updated = product.withCost(input.costClp);
    await _products.save(updated);
    return updated;
  }
}