import '../domain/domain.dart';
import 'ports/product_repository.dart';

class InMemoryProductRepository implements ProductRepository {
  final _byId = <ProductId, Product>{};

  static bool _visibleForSale(Product product, bool excludeCatalogHidden) =>
      !excludeCatalogHidden || !product.catalogHidden;

  @override
  Future<void> save(Product product) async {
    _byId[product.id] = product;
  }

  @override
  Future<Product?> findById(StoreId storeId, ProductId id) async {
    final p = _byId[id];
    if (p == null || p.storeId != storeId) return null;
    return p;
  }

  @override
  Future<Product?> findByBarcode(StoreId storeId, String barcode) async {
    for (final p in _byId.values) {
      if (p.storeId == storeId && p.barcode == barcode) return p;
    }
    return null;
  }

  @override
  Future<Product?> findByShortPlu(StoreId storeId, String shortPlu) async {
    final normalized = ProductShortPlu.normalize(shortPlu);
    if (normalized == null) return null;
    for (final p in _byId.values) {
      if (p.storeId == storeId && p.shortPlu == normalized) return p;
    }
    return null;
  }

  @override
  Future<List<Product>> search(
    StoreId storeId,
    String query, {
    String? categoryId,
    bool excludeCatalogHidden = true,
  }) async {
    final q = query.trim();
    final catFilter = categoryId?.trim();

    if (q.isEmpty) {
      if (catFilter == null || catFilter.isEmpty) return [];
      final list = _byId.values
          .where(
            (p) =>
                p.storeId == storeId &&
                p.categoryId == catFilter &&
                _visibleForSale(p, excludeCatalogHidden),
          )
          .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    }

    final byShortPlu = await findByShortPlu(storeId, q);
    if (byShortPlu != null) {
      if (!_visibleForSale(byShortPlu, excludeCatalogHidden)) return [];
      if (catFilter != null &&
          catFilter.isNotEmpty &&
          byShortPlu.categoryId != catFilter) {
        return [];
      }
      return [byShortPlu];
    }

    final byBarcode = await findByBarcode(storeId, q);
    if (byBarcode != null) {
      if (!_visibleForSale(byBarcode, excludeCatalogHidden)) return [];
      if (catFilter != null &&
          catFilter.isNotEmpty &&
          byBarcode.categoryId != catFilter) {
        return [];
      }
      return [byBarcode];
    }

    for (final p in _byId.values) {
      if (p.storeId == storeId && p.qrPayload == q) {
        if (!_visibleForSale(p, excludeCatalogHidden)) return [];
        if (catFilter != null &&
            catFilter.isNotEmpty &&
            p.categoryId != catFilter) {
          return [];
        }
        return [p];
      }
    }
    final productId = parseProductIdFromScan(q);
    if (productId != null) {
      final byId = await findById(storeId, productId);
      if (byId != null) {
        if (!_visibleForSale(byId, excludeCatalogHidden)) return [];
        if (catFilter != null &&
            catFilter.isNotEmpty &&
            byId.categoryId != catFilter) {
          return [];
        }
        return [byId];
      }
    }

    final lower = q.toLowerCase();
    final matches = _byId.values.where((p) {
      if (p.storeId != storeId) return false;
      if (!_visibleForSale(p, excludeCatalogHidden)) return false;
      if (catFilter != null &&
          catFilter.isNotEmpty &&
          p.categoryId != catFilter) {
        return false;
      }
      if (p.name.toLowerCase().contains(lower)) return true;
      final plu = p.shortPlu?.toLowerCase() ?? '';
      if (plu.isNotEmpty && plu.contains(lower)) return true;
      final brand = p.brand?.toLowerCase() ?? '';
      return brand.isNotEmpty && brand.contains(lower);
    }).toList();
    matches.sort((a, b) => a.name.compareTo(b.name));
    return matches;
  }

  @override
  Future<List<Product>> listByStore(StoreId storeId) async {
    final list = _byId.values.where((p) => p.storeId == storeId).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }
}