import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

class SetProductPhysicalSpecsInput {
  const SetProductPhysicalSpecsInput({
    required this.storeId,
    required this.productId,
    this.weightGrams,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
  });

  final StoreId storeId;
  final ProductId productId;
  final int? weightGrams;
  final int? lengthCm;
  final int? widthCm;
  final int? heightCm;
}

/// Actualiza peso y dimensiones informativos (RF-109).
class SetProductPhysicalSpecs {
  SetProductPhysicalSpecs(this._products, this._sessions);

  final ProductRepository _products;
  final SessionProvider _sessions;

  Future<Product> call(SetProductPhysicalSpecsInput input) async {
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
    final updated = product.withPhysicalSpecs(
      weightGrams: input.weightGrams,
      lengthCm: input.lengthCm,
      widthCm: input.widthCm,
      heightCm: input.heightCm,
    );
    await _products.save(updated);
    return updated;
  }
}