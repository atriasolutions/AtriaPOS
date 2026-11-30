import 'failures.dart';
import 'store_id.dart';
import 'store_product_category_id.dart';

/// Categoría interna de catálogo por tienda (R7 / RF-100).
class StoreProductCategory {
  StoreProductCategory({
    required this.id,
    required this.storeId,
    required this.name,
  });

  final StoreProductCategoryId id;
  final StoreId storeId;
  final String name;

  static StoreProductCategory create({
    required StoreId storeId,
    required String name,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('El nombre de la categoría es obligatorio');
    }
    return StoreProductCategory(
      id: newStoreProductCategoryId(),
      storeId: storeId,
      name: trimmed,
    );
  }
}