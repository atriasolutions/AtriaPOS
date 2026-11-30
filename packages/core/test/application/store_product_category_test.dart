import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryStoreProductCategoryRepository categories;
  late InMemoryProductRepository products;
  late CreateStoreProductCategory createCategory;
  late CreateProduct createProduct;
  late SearchProducts search;

  setUp(() {
    categories = InMemoryStoreProductCategoryRepository();
    products = InMemoryProductRepository();
    final sessions = InMemorySessionProvider.supervisor();
    createCategory = CreateStoreProductCategory(categories, sessions);
    createProduct = CreateProduct(products, sessions, null, categories);
    search = SearchProducts(products);
  });

  test('SC-195-01 crear categoría y producto asignado', () async {
    final cat = await createCategory(
      const CreateStoreProductCategoryInput(storeId: storeId, name: 'Lácteos'),
    );
    await createProduct(
      CreateProductInput(
        storeId: storeId,
        name: 'Leche',
        salePriceClp: 900,
        categoryId: cat.id,
      ),
    );
    final results = await search(storeId, '', categoryId: cat.id);
    expect(results, hasLength(1));
    expect(results.first.categoryId, cat.id);
  });

  test('SC-195-02 categoría inválida en producto → VALIDACION', () async {
    expect(
      () => createProduct(
        const CreateProductInput(
          storeId: storeId,
          name: 'X',
          salePriceClp: 100,
          categoryId: 'no-existe',
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });
}