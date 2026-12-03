import '../../domain/domain.dart';

abstract class ProductRepository {
  Future<void> save(Product product);

  Future<Product?> findById(StoreId storeId, ProductId id);

  Future<Product?> findByBarcode(StoreId storeId, String barcode);

  Future<Product?> findByShortPlu(StoreId storeId, String shortPlu);

  Future<List<Product>> search(
    StoreId storeId,
    String query, {
    String? categoryId,
    bool excludeCatalogHidden = true,
  });

  Future<List<Product>> listByStore(StoreId storeId);
}