import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-181-API-01 ProductService.listLowStockAlerts', () async {
    final repo = InMemoryProductRepository();
    final sessions = InMemorySessionProvider.cajero();
    await repo.save(
      Product.create(
        id: 'p1',
        storeId: storeId,
        name: 'Item',
        salePriceClp: 1000,
        initialStock: 1,
      ),
    );
    final service = ProductService(
      repository: repo,
      sessionProvider: sessions,
    );

    final result = await service.listLowStockAlerts(storeId);

    expect(result, isA<ApiSuccess<LowStockAlertsResponse>>());
    final data = (result as ApiSuccess<LowStockAlertsResponse>).data;
    expect(data.alertCount, 1);
    expect(data.items.single.productId, 'p1');
  });

  test('SC-181-API-02 sin sesión', () async {
    final service = ProductService(sessionProvider: InMemorySessionProvider());
    final result = await service.listLowStockAlerts(storeId);
    expect(result, isA<ApiFailure<LowStockAlertsResponse>>());
    expect((result as ApiFailure).statusCode, 401);
  });
}