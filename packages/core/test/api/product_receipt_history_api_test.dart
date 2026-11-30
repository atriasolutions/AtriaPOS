import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InventoryService inventory;
  late ProductService products;

  setUp(() async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: storeId,
        rutRaw: '76123456-0',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    final productRepo = InMemoryProductRepository();
    final movementRepo = InMemoryStockMovementRepository();
    products = ProductService(repository: productRepo);
    inventory = InventoryService(
      storeRepository: stores,
      productRepository: productRepo,
      stockMovementRepository: movementRepo,
      sessionProvider: InMemorySessionProvider.supervisor(),
    );
  });

  test('SC-196-API-01 historial tras ingreso', () async {
    final created = await products.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Aceite',
        salePriceClp: 2500,
        initialStock: 1,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;

    final receipt = await inventory.recordStockReceipt(
      storeId,
      productId,
      const StockReceiptRequest(
        quantity: 6,
        guideRef: 'GD-55',
        lotRef: 'L-9',
        lotExpiry: '2027-12-31T00:00:00.000Z',
      ),
    );
    expect(receipt, isA<ApiSuccess<StockReceiptResponse>>());

    final history = await inventory.listProductReceiptHistory(
      storeId,
      productId,
    );
    expect(history, isA<ApiSuccess<ListProductReceiptHistoryResponse>>());
    final items =
        (history as ApiSuccess<ListProductReceiptHistoryResponse>).data.items;
    expect(items, isNotEmpty);
    expect(items.first.guideRef, 'GD-55');
    expect(items.first.lotRef, 'L-9');
    expect(items.first.lotExpiry, isNotNull);
  });
}