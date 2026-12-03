import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryProductRepository repository;
  late InMemorySessionProvider sessions;
  late CreateProduct createProduct;
  late ListProductMargins listMargins;

  setUp(() {
    repository = InMemoryProductRepository();
    sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(repository, sessions);
    listMargins = ListProductMargins(repository, sessions);
  });

  test('SC-236-07 lista margenes y sin dato', () async {
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Con costo',
        salePriceClp: 1000,
        costClp: 400,
      ),
    );
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Sin costo',
        salePriceClp: 800,
      ),
    );
    final snapshot = await listMargins(storeId);
    expect(snapshot.items, hasLength(2));
    final withCost = snapshot.items.firstWhere((i) => i.name == 'Con costo');
    expect(withCost.marginClp, 600);
    expect(withCost.marginPercent, 60);
    final without = snapshot.items.firstWhere((i) => i.name == 'Sin costo');
    expect(without.costClp, isNull);
    expect(without.marginClp, isNull);
    expect(snapshot.withCostCount, 1);
  });

  test('SC-236-08 cajero no ve reporte', () async {
    sessions = InMemorySessionProvider.cajero();
    listMargins = ListProductMargins(repository, sessions);
    expect(
      () => listMargins(storeId),
      throwsA(isA<ForbiddenFailure>()),
    );
  });
}