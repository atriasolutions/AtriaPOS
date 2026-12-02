import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_photo_storage.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

class SetProductPhotoInput {
  const SetProductPhotoInput({
    required this.storeId,
    required this.productId,
    required this.imageBytes,
  });

  final StoreId storeId;
  final ProductId productId;
  final List<int> imageBytes;
}

class SetProductPhoto {
  SetProductPhoto(
    this._products,
    this._photos,
    this._sessions,
  );

  final ProductRepository _products;
  final ProductPhotoStorage _photos;
  final SessionProvider _sessions;

  Future<Product> call(SetProductPhotoInput input) async {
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

    final ext = ProductPhotoPolicy.validateAndInferExtension(input.imageBytes);
    final previous = product.photoLocalPath;
    final relative = await _photos.saveProductPhoto(
      input.storeId,
      input.productId,
      input.imageBytes,
      ext,
    );
    if (previous != null && previous != relative) {
      await _photos.deletePhoto(previous);
    }
    final updated = product.withPhotoLocalPath(relative);
    await _products.save(updated);
    return updated;
  }
}