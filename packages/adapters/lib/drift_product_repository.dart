import 'package:core/atria_pos_core.dart';
import 'package:drift/drift.dart';

import 'src/database.dart';

class DriftProductRepository implements ProductRepository {
  DriftProductRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> save(Product product) async {
    await _db.into(_db.products).insertOnConflictUpdate(
          ProductsCompanion(
            id: Value(product.id),
            storeId: Value(product.storeId),
            name: Value(product.name),
            salePriceClp: Value(product.salePriceClp),
            costClp: Value(product.costClp),
            barcode: Value(product.barcode),
            brand: Value(product.brand),
            categoryId: Value(product.categoryId),
            shortPlu: Value(product.shortPlu),
            qrPayload: Value(product.qrPayload),
            stock: Value(product.stock),
            blockWhenOutOfStock: Value(product.blockWhenOutOfStock),
            lowStockThreshold: Value(product.lowStockThreshold),
            catalogHidden: Value(product.catalogHidden),
            photoLocalPath: Value(product.photoLocalPath),
            weightGrams: Value(product.weightGrams),
            lengthCm: Value(product.lengthCm),
            widthCm: Value(product.widthCm),
            heightCm: Value(product.heightCm),
          ),
        );
  }

  static bool _visibleForSale(Product product, bool excludeCatalogHidden) =>
      !excludeCatalogHidden || !product.catalogHidden;

  @override
  Future<Product?> findById(StoreId storeId, ProductId id) async {
    final row = await (_db.select(_db.products)
          ..where((t) => t.id.equals(id) & t.storeId.equals(storeId)))
        .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<Product?> findByShortPlu(StoreId storeId, String shortPlu) async {
    final normalized = ProductShortPlu.normalize(shortPlu);
    if (normalized == null) return null;
    final row = await (_db.select(_db.products)
          ..where(
            (t) => t.storeId.equals(storeId) & t.shortPlu.equals(normalized),
          ))
        .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<Product?> findByBarcode(StoreId storeId, String barcode) async {
    final row = await (_db.select(_db.products)
          ..where(
            (t) => t.storeId.equals(storeId) & t.barcode.equals(barcode),
          ))
        .getSingleOrNull();
    return row == null ? null : _map(row);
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
      final rows = await (_db.select(_db.products)
            ..where(
              (t) => t.storeId.equals(storeId) & t.categoryId.equals(catFilter),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();
      return rows
          .map(_map)
          .where((p) => _visibleForSale(p, excludeCatalogHidden))
          .toList();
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

    final byQr = await (_db.select(_db.products)
          ..where((t) => t.storeId.equals(storeId) & t.qrPayload.equals(q)))
        .getSingleOrNull();
    if (byQr != null) {
      final mapped = _map(byQr);
      if (!_visibleForSale(mapped, excludeCatalogHidden)) return [];
      if (catFilter != null &&
          catFilter.isNotEmpty &&
          mapped.categoryId != catFilter) {
        return [];
      }
      return [mapped];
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
    final rows = await (_db.select(_db.products)
          ..where((t) => t.storeId.equals(storeId))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    return rows
        .where((r) {
          if (excludeCatalogHidden && r.catalogHidden) return false;
          if (catFilter != null &&
              catFilter.isNotEmpty &&
              r.categoryId != catFilter) {
            return false;
          }
          if (r.name.toLowerCase().contains(lower)) return true;
          final plu = r.shortPlu?.toLowerCase() ?? '';
          if (plu.isNotEmpty && plu.contains(lower)) return true;
          final brand = r.brand?.toLowerCase() ?? '';
          return brand.isNotEmpty && brand.contains(lower);
        })
        .map(_map)
        .toList();
  }

  @override
  Future<List<Product>> listByStore(StoreId storeId) async {
    final rows = await (_db.select(_db.products)
          ..where((t) => t.storeId.equals(storeId))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    return rows.map(_map).toList();
  }

  Product _map(ProductRow row) => Product(
        id: row.id,
        storeId: row.storeId,
        name: row.name,
        salePriceClp: row.salePriceClp,
        costClp: row.costClp,
        barcode: row.barcode,
        brand: row.brand,
        categoryId: row.categoryId,
        shortPlu: row.shortPlu,
        qrPayload: row.qrPayload,
        stock: row.stock,
        blockWhenOutOfStock: row.blockWhenOutOfStock,
        lowStockThreshold: row.lowStockThreshold,
        catalogHidden: row.catalogHidden,
        photoLocalPath: row.photoLocalPath,
        weightGrams: row.weightGrams,
        lengthCm: row.lengthCm,
        widthCm: row.widthCm,
        heightCm: row.heightCm,
      );
}