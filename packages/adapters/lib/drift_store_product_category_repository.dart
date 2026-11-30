import 'package:core/atria_pos_core.dart';
import 'package:drift/drift.dart';

import 'src/database.dart';

class DriftStoreProductCategoryRepository
    implements StoreProductCategoryRepository {
  DriftStoreProductCategoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<StoreProductCategory?> findById(
    StoreId storeId,
    StoreProductCategoryId id,
  ) async {
    final row = await (_db.select(_db.storeProductCategories)
          ..where((t) => t.id.equals(id) & t.storeId.equals(storeId)))
        .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<List<StoreProductCategory>> listByStore(StoreId storeId) async {
    final rows = await (_db.select(_db.storeProductCategories)
          ..where((t) => t.storeId.equals(storeId))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    return rows.map(_map).toList();
  }

  @override
  Future<void> save(StoreProductCategory category) async {
    await _db.into(_db.storeProductCategories).insertOnConflictUpdate(
          StoreProductCategoriesCompanion(
            id: Value(category.id),
            storeId: Value(category.storeId),
            name: Value(category.name),
          ),
        );
  }

  StoreProductCategory _map(StoreProductCategoryRow row) =>
      StoreProductCategory(
        id: row.id,
        storeId: row.storeId,
        name: row.name,
      );
}