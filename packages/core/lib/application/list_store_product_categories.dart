import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/session_provider.dart';
import 'ports/store_product_category_repository.dart';

class ListStoreProductCategories {
  ListStoreProductCategories(this._repo, this._sessions);

  final StoreProductCategoryRepository _repo;
  final SessionProvider _sessions;

  Future<List<StoreProductCategory>> call(StoreId storeId) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.vender,
    );
    return _repo.listByStore(storeId);
  }
}