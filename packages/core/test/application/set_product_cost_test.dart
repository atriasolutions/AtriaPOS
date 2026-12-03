import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryProductRepository repository;
  late InMemorySessionProvider sessions;
  late CreateProduct createProduct;
  late SetProductCost setCost;

  setUp(() {
    repository = InMemoryProductRepository();
    sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(repository, sessions);
    setCost = SetProductCost(repository, sessions);
  });

  test('SC-236-04 persiste costo', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Yogurt',
        salePriceClp: 1000,
      ),
    );
    final updated = await setCost(
      SetProductCostInput(
        storeId: storeId,
        productId: created.id,
        costClp: 650,
      ),
    );
    expect(updated.costClp, 650);
    final reloaded = await repository.findById(storeId, created.id);
    expect(reloaded?.costClp, 650);
  });

  test('SC-236-05 rechaza costo negativo', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Pan',
        salePriceClp: 500,
      ),
    );
    expect(
      () => setCost(
        SetProductCostInput(
          storeId: storeId,
          productId: created.id,
          costClp: -1,
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-236-06 cajero no autorizado', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Aceite',
        salePriceClp: 2500,
      ),
    );
    sessions = InMemorySessionProvider.cajero();
    setCost = SetProductCost(repository, sessions);
    expect(
      () => setCost(
        SetProductCostInput(
          storeId: storeId,
          productId: created.id,
          costClp: 100,
        ),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });
}