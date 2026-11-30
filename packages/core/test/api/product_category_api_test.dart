import 'package:core/api/api.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late ProductService service;

  setUp(() {
    service = ProductService();
  });

  test('SC-195-API-01 listar y crear categoría', () async {
    final created = await service.createStoreProductCategory(
      storeId,
      const CreateStoreProductCategoryRequest(name: 'Abarrotes'),
    );
    expect(created, isA<ApiSuccess<StoreProductCategoryItemResponse>>());

    final list = await service.listStoreProductCategories(storeId);
    expect(list, isA<ApiSuccess<ListStoreProductCategoriesResponse>>());
    final items =
        (list as ApiSuccess<ListStoreProductCategoriesResponse>).data.items;
    expect(items, hasLength(1));
    expect(items.first.name, 'Abarrotes');
  });

  test('SC-195-API-02 búsqueda filtrada por categoría', () async {
    final cat = await service.createStoreProductCategory(
      storeId,
      const CreateStoreProductCategoryRequest(name: 'Bebidas'),
    );
    final catId =
        (cat as ApiSuccess<StoreProductCategoryItemResponse>).data.id;
    await service.createProduct(
      storeId,
      CreateProductRequest(
        name: 'Jugo',
        salePriceClp: 700,
        categoryId: catId,
      ),
    );
    await service.createProduct(
      storeId,
      const CreateProductRequest(name: 'Pan', salePriceClp: 400),
    );

    final filtered = await service.searchProducts(
      storeId,
      '',
      categoryId: catId,
    );
    final items =
        (filtered as ApiSuccess<SearchProductsResponse>).data.items;
    expect(items, hasLength(1));
    expect(items.first.name, 'Jugo');
    expect(items.first.categoryName, 'Bebidas');
  });
}