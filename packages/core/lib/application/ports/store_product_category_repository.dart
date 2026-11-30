import '../../domain/domain.dart';

abstract class StoreProductCategoryRepository {
  Future<void> save(StoreProductCategory category);

  Future<StoreProductCategory?> findById(
    StoreId storeId,
    StoreProductCategoryId id,
  );

  Future<List<StoreProductCategory>> listByStore(StoreId storeId);
}