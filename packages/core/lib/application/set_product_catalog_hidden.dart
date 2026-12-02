import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

class SetProductCatalogHiddenInput {
  const SetProductCatalogHiddenInput({
    required this.storeId,
    required this.productId,
    required this.catalogHidden,
  });

  final StoreId storeId;
  final ProductId productId;
  final bool catalogHidden;
}

/// Marca SKU visible u oculto en Vender (RF-106, DEC-035).
class SetProductCatalogHidden {
  SetProductCatalogHidden(this._products, this._sessions);

  final ProductRepository _products;
  final SessionProvider _sessions;

  Future<Product> call(SetProductCatalogHiddenInput input) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.configurarCatalogo,
    );
    final product =
        await _products.findById(input.storeId, input.productId);
    if (product == null) {
      throw NotFoundFailure(
        'Producto no encontrado',
        details: {'productId': input.productId},
      );
    }
    final updated = product.withCatalogHidden(input.catalogHidden);
    await _products.save(updated);
    return updated;
  }
}