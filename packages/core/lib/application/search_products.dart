import '../domain/domain.dart';
import 'ports/product_repository.dart';

class SearchProducts {
  SearchProducts(this._repository);

  final ProductRepository _repository;

  Future<List<Product>> call(
    StoreId storeId,
    String query, {
    String? categoryId,
    bool excludeCatalogHidden = true,
  }) {
    return _repository.search(
      storeId,
      query,
      categoryId: categoryId,
      excludeCatalogHidden: excludeCatalogHidden,
    );
  }
}