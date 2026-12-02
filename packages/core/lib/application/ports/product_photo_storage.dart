import '../../domain/domain.dart';

/// Almacenamiento local de fotos por SKU (ruta relativa persistida en producto).
abstract class ProductPhotoStorage {
  /// Guarda bytes y devuelve ruta relativa bajo el directorio de datos.
  Future<String> saveProductPhoto(
    StoreId storeId,
    ProductId productId,
    List<int> imageBytes,
    String fileExtension,
  );

  Future<void> deletePhoto(String relativePath);

  Future<List<int>?> readPhoto(String relativePath);

  /// Ruta absoluta para que la UI cargue el archivo (SLICE-217).
  String? resolveAbsolutePath(String? relativePath);
}