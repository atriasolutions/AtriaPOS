import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/session_provider.dart';
import 'ports/store_product_category_repository.dart';

class CreateStoreProductCategoryInput {
  const CreateStoreProductCategoryInput({
    required this.storeId,
    required this.name,
  });

  final StoreId storeId;
  final String name;
}

class CreateStoreProductCategory {
  CreateStoreProductCategory(this._repo, this._sessions);

  final StoreProductCategoryRepository _repo;
  final SessionProvider _sessions;

  Future<StoreProductCategory> call(CreateStoreProductCategoryInput input) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.configurarCatalogo,
    );
    final category = StoreProductCategory.create(
      storeId: input.storeId,
      name: input.name,
    );
    await _repo.save(category);
    return category;
  }
}