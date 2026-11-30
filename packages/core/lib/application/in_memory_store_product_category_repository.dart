import '../domain/domain.dart';
import 'ports/store_product_category_repository.dart';

class InMemoryStoreProductCategoryRepository
    implements StoreProductCategoryRepository {
  final _byId = <StoreProductCategoryId, StoreProductCategory>{};

  @override
  Future<void> save(StoreProductCategory category) async {
    _byId[category.id] = category;
  }

  @override
  Future<StoreProductCategory?> findById(
    StoreId storeId,
    StoreProductCategoryId id,
  ) async {
    final c = _byId[id];
    if (c == null || c.storeId != storeId) return null;
    return c;
  }

  @override
  Future<List<StoreProductCategory>> listByStore(StoreId storeId) async {
    final list =
        _byId.values.where((c) => c.storeId == storeId).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }
}