import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_photo_storage.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

class ClearProductPhotoInput {
  const ClearProductPhotoInput({
    required this.storeId,
    required this.productId,
  });

  final StoreId storeId;
  final ProductId productId;
}

class ClearProductPhoto {
  ClearProductPhoto(
    this._products,
    this._photos,
    this._sessions,
  );

  final ProductRepository _products;
  final ProductPhotoStorage _photos;
  final SessionProvider _sessions;

  Future<Product> call(ClearProductPhotoInput input) async {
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
    final path = product.photoLocalPath;
    if (path != null) {
      await _photos.deletePhoto(path);
    }
    final updated = product.withPhotoLocalPath(null);
    await _products.save(updated);
    return updated;
  }
}