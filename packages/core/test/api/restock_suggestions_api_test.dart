import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-232-API-01 listRestockSuggestions', () async {
    final repo = InMemoryProductRepository();
    await repo.save(
      Product.create(
        id: 'p1',
        storeId: storeId,
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 2,
      ),
    );
    final service = ProductService(
      repository: repo,
      sessionProvider: InMemorySessionProvider.supervisor(),
    );
    final result = await service.listRestockSuggestions(storeId);
    expect(result, isA<ApiSuccess<RestockSuggestionsResponse>>());
    final data = (result as ApiSuccess<RestockSuggestionsResponse>).data;
    expect(data.items, hasLength(1));
    expect(data.items.single.suggestedQty, 3);
  });

  test('SC-232-API-02 cajero 403', () async {
    final service = ProductService(
      sessionProvider: InMemorySessionProvider.cajero(),
    );
    final result = await service.listRestockSuggestions(storeId);
    expect(result, isA<ApiFailure<RestockSuggestionsResponse>>());
    expect((result as ApiFailure).statusCode, 403);
  });
}
