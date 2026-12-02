import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  Future<RestockSuggestionsSnapshot> run({
    required List<Product> catalog,
    SessionProvider? sessions,
  }) async {
    final products = InMemoryProductRepository();
    for (final p in catalog) {
      await products.save(p);
    }
    return ListRestockSuggestions(
      products,
      sessions ?? InMemorySessionProvider.supervisor(),
    )(storeId);
  }

  test('SC-232-01 sugerido = umbral − stock', () async {
    final result = await run(
      catalog: [
        Product.create(
          id: 'p1',
          storeId: storeId,
          name: 'Pan',
          salePriceClp: 500,
          initialStock: 2,
        ),
      ],
    );
    expect(result.items, hasLength(1));
    expect(result.items.single.suggestedQty, 3);
    expect(result.items.single.lowStockThreshold, 5);
  });

  test('SC-232-02 stock sobre umbral no aparece', () async {
    final result = await run(
      catalog: [
        Product.create(
          id: 'p_ok',
          storeId: storeId,
          name: 'Agua',
          salePriceClp: 300,
          initialStock: 20,
        ),
      ],
    );
    expect(result.items, isEmpty);
  });

  test('SC-232-03 stock igual al umbral no pide unidades', () async {
    final result = await run(
      catalog: [
        Product.create(
          id: 'p_eq',
          storeId: storeId,
          name: 'Leche',
          salePriceClp: 900,
          initialStock: 5,
        ),
      ],
    );
    expect(result.items, isEmpty);
  });

  test('SC-232-04 umbral custom y orden por cantidad a pedir', () async {
    final result = await run(
      catalog: [
        Product.create(
          id: 'p_a',
          storeId: storeId,
          name: 'Zeta',
          salePriceClp: 100,
          initialStock: 4,
        ),
        Product.create(
          id: 'p_b',
          storeId: storeId,
          name: 'Alfa',
          salePriceClp: 100,
          initialStock: 1,
          lowStockThreshold: 10,
        ),
      ],
    );
    expect(result.items.map((i) => i.productId).toList(), ['p_b', 'p_a']);
    expect(result.items.first.suggestedQty, 9);
    expect(result.items.last.suggestedQty, 1);
  });

  test('SC-232-05 cajero sin consultarReportes', () async {
    expect(
      () => run(
        catalog: const [],
        sessions: InMemorySessionProvider.cajero(),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });
}
