import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-181-01 lista productos bajo umbral efectivo', () async {
    final products = InMemoryProductRepository();
    final sessions = InMemorySessionProvider.cajero();
    await products.save(
      Product.create(
        id: 'p_low',
        storeId: storeId,
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 2,
      ),
    );
    await products.save(
      Product.create(
        id: 'p_ok',
        storeId: storeId,
        name: 'Agua',
        salePriceClp: 300,
        initialStock: 20,
      ),
    );

    final result = await ListLowStockAlerts(products, sessions)(storeId);

    expect(result.alertCount, 1);
    expect(result.items, hasLength(1));
    expect(result.items.single.productId, 'p_low');
    expect(result.items.single.lowStockThreshold, 5);
    expect(result.defaultLowStockThreshold, 5);
  });

  test('SC-181-02 umbral custom por producto', () async {
    final products = InMemoryProductRepository();
    final sessions = InMemorySessionProvider.cajero();
    await products.save(
      Product.create(
        id: 'p_custom',
        storeId: storeId,
        name: 'Vino',
        salePriceClp: 8000,
        initialStock: 8,
        lowStockThreshold: 10,
      ),
    );

    final result = await ListLowStockAlerts(products, sessions)(storeId);

    expect(result.items, hasLength(1));
    expect(result.items.single.lowStockThreshold, 10);
  });

  test('SC-181-03 sin sesión', () async {
    final products = InMemoryProductRepository();
    final sessions = InMemorySessionProvider();

    expect(
      () => ListLowStockAlerts(products, sessions)(storeId),
      throwsA(isA<CredentialFailure>()),
    );
  });

  test('SC-181-04 orden por stock ascendente', () async {
    final products = InMemoryProductRepository();
    final sessions = InMemorySessionProvider.supervisor();
    await products.save(
      Product.create(
        id: 'p_a',
        storeId: storeId,
        name: 'Zeta',
        salePriceClp: 100,
        initialStock: 3,
      ),
    );
    await products.save(
      Product.create(
        id: 'p_b',
        storeId: storeId,
        name: 'Alfa',
        salePriceClp: 100,
        initialStock: 1,
      ),
    );

    final result = await ListLowStockAlerts(products, sessions)(storeId);

    expect(result.items.map((i) => i.productId), ['p_b', 'p_a']);
  });
}