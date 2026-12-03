import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryProductRepository repository;
  late CreateProduct createProduct;
  late SearchProducts searchProducts;

  setUp(() {
    repository = InMemoryProductRepository();
    final sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(repository, sessions);
    searchProducts = SearchProducts(repository);
  });

  test('SC-235-01 crea producto con PLU opcional', () async {
    final product = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Yogurt natural',
        salePriceClp: 990,
        shortPlu: 'yog-01',
      ),
    );
    expect(product.shortPlu, 'YOG-01');
  });

  test('SC-235-02 PLU duplicado en tienda → CONFLICTO', () async {
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Producto A',
        salePriceClp: 100,
        shortPlu: 'ABC',
      ),
    );
    expect(
      () => createProduct(
        const CreateProductInput(
          storeId: storeId,
          name: 'Producto B',
          salePriceClp: 200,
          shortPlu: 'abc',
        ),
      ),
      throwsA(
        isA<ConflictFailure>().having(
          (e) => e.message,
          'message',
          contains('PLU'),
        ),
      ),
    );
  });

  test('SC-235-03 búsqueda exacta por PLU', () async {
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Arroz 1kg',
        salePriceClp: 1500,
        shortPlu: 'ARZ-1',
      ),
    );
    final results = await searchProducts(storeId, 'arz-1');
    expect(results, hasLength(1));
    expect(results.first.name, 'Arroz 1kg');
    expect(results.first.shortPlu, 'ARZ-1');
  });

  test('SC-235-04 PLU inválido → VALIDACION', () async {
    expect(
      () => createProduct(
        const CreateProductInput(
          storeId: storeId,
          name: 'Mal PLU',
          salePriceClp: 100,
          shortPlu: 'con espacio',
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });
}