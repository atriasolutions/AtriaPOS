import '../domain/domain.dart';
import 'ports/product_photo_storage.dart';

class InMemoryProductPhotoStorage implements ProductPhotoStorage {
  final _bytesByPath = <String, List<int>>{};

  @override
  Future<String> saveProductPhoto(
    StoreId storeId,
    ProductId productId,
    List<int> imageBytes,
    String fileExtension,
  ) async {
    final rel =
        'product-photos/$storeId/$productId.$fileExtension';
    _bytesByPath[rel] = List<int>.from(imageBytes);
    return rel;
  }

  @override
  Future<void> deletePhoto(String relativePath) async {
    _bytesByPath.remove(relativePath);
  }

  @override
  Future<List<int>?> readPhoto(String relativePath) async {
    return _bytesByPath[relativePath];
  }

  @override
  String? resolveAbsolutePath(String? relativePath) {
    if (relativePath == null) return null;
    return 'memory://$relativePath';
  }
}