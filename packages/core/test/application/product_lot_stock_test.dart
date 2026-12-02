import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryStoreRepository stores;
  late InMemoryProductRepository products;
  late InMemoryStockMovementRepository movements;
  late InMemoryProductLotStockRepository lotStock;
  late InMemorySessionProvider sessions;
  late CreateProduct createProduct;
  late RecordStockReceipt recordReceipt;
  late ListProductLotStock listLotStock;

  setUp(() async {
    stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: storeId,
        rutRaw: '76123456-0',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    products = InMemoryProductRepository();
    movements = InMemoryStockMovementRepository();
    lotStock = InMemoryProductLotStockRepository();
    sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(products, sessions);
    recordReceipt = RecordStockReceipt(
      stores,
      products,
      movements,
      sessions,
      lotStock,
    );
    listLotStock = ListProductLotStock(products, lotStock, sessions);
  });

  test('SC-219-01 ingreso actualiza saldo por lote', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Yogurt',
        salePriceClp: 600,
        initialStock: 0,
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: created.id,
        quantity: 12,
        guideRef: 'G-1',
        lotRef: 'L-AAA',
        lotExpiry: DateTime.utc(2027, 1, 15),
      ),
    );
    final lots = await listLotStock(storeId, created.id);
    expect(lots, hasLength(1));
    expect(lots.single.lotRef, 'L-AAA');
    expect(lots.single.quantity, 12);
    expect(lots.single.lotExpiry, DateTime.utc(2027, 1, 15));
  });

  test('SC-219-02 mismo lote acumula cantidad', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Galletas',
        salePriceClp: 500,
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: created.id,
        quantity: 5,
        guideRef: 'G-2',
        lotRef: 'L-MERGE',
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: created.id,
        quantity: 3,
        guideRef: 'G-3',
        lotRef: 'l-merge',
      ),
    );
    final lots = await listLotStock(storeId, created.id);
    expect(lots.single.lotRef, 'L-MERGE');
    expect(lots.single.quantity, 8);
  });

  test('SC-219-03 orden FEFO por caducidad', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Leche',
        salePriceClp: 1100,
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: created.id,
        quantity: 4,
        guideRef: 'G-A',
        lotRef: 'L-LATE',
        lotExpiry: DateTime.utc(2027, 6, 1),
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: created.id,
        quantity: 6,
        guideRef: 'G-B',
        lotRef: 'L-EARLY',
        lotExpiry: DateTime.utc(2027, 3, 1),
      ),
    );
    final lots = await listLotStock(storeId, created.id);
    expect(lots, hasLength(2));
    expect(lots.first.lotRef, 'L-EARLY');
    expect(lots.last.lotRef, 'L-LATE');
  });

  test('SC-219-04 sin lote no crea saldo', () async {
    final store = await stores.findById(storeId);
    await stores.save(
      store!.withOperationalOverrides(
        const StoreOperationalOverrides(receiptRequiresGuiaLote: false),
      ),
    );
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Genérico',
        salePriceClp: 200,
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: created.id,
        quantity: 10,
        guideRef: '',
        lotRef: '',
      ),
    );
    final lots = await listLotStock(storeId, created.id);
    expect(lots, isEmpty);
  });
}