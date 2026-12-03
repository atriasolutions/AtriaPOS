import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-236-API-01 listProductMargins', () async {
    final repository = InMemoryProductRepository();
    final service = ProductService(
      repository: repository,
      sessionProvider: InMemorySessionProvider.supervisor(),
    );
    await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Leche',
        salePriceClp: 1200,
        costClp: 900,
      ),
    );
    final result = await service.listProductMargins(storeId);
    expect(result, isA<ApiSuccess<ProductMarginsResponse>>());
    final data = (result as ApiSuccess<ProductMarginsResponse>).data;
    expect(data.items.single.marginClp, 300);
    expect(data.withCostCount, 1);
  });

  test('SC-236-API-02 setProductCost', () async {
    final repository = InMemoryProductRepository();
    final service = ProductService(
      repository: repository,
      sessionProvider: InMemorySessionProvider.supervisor(),
    );
    final created = await service.createProduct(
      storeId,
      const CreateProductRequest(name: 'Queso', salePriceClp: 2500),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    final updated = await service.setProductCost(
      storeId,
      productId,
      const SetProductCostRequest(costClp: 1800),
    );
    expect(updated, isA<ApiSuccess<ProductResponse>>());
    expect((updated as ApiSuccess<ProductResponse>).data.costClp, 1800);
  });
}