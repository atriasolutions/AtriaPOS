import '../domain/domain.dart';
import 'ports/product_photo_storage.dart';
import 'ports/product_repository.dart';

class GetProductPhotoBytes {
  GetProductPhotoBytes(this._products, this._photos);

  final ProductRepository _products;
  final ProductPhotoStorage _photos;

  Future<List<int>> call(StoreId storeId, ProductId productId) async {
    final product = await _products.findById(storeId, productId);
    if (product == null) {
      throw NotFoundFailure(
        'Producto no encontrado',
        details: {'productId': productId},
      );
    }
    final path = product.photoLocalPath;
    if (path == null) {
      throw NotFoundFailure(
        'El producto no tiene foto',
        details: {'productId': productId},
      );
    }
    final bytes = await _photos.readPhoto(path);
    if (bytes == null || bytes.isEmpty) {
      throw NotFoundFailure(
        'Archivo de foto no encontrado',
        details: {'photoLocalPath': path},
      );
    }
    return bytes;
  }
}