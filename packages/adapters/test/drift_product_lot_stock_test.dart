import 'package:adapters/adapters.dart';
import 'package:core/atria_pos_core.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late AppDatabase db;
  late DriftStoreRepository storeRepo;
  late DriftProductRepository products;
  late DriftStockMovementRepository movements;
  late DriftProductLotStockRepository lotStock;
  late InMemorySessionProvider sessions;
  late CreateProduct createProduct;
  late RecordStockReceipt recordReceipt;
  late ListProductLotStock listLots;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    storeRepo = DriftStoreRepository(db);
    await storeRepo.save(
      Store.create(
        id: storeId,
        rutRaw: '76123456-0',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    products = DriftProductRepository(db);
    movements = DriftStockMovementRepository(db);
    lotStock = DriftProductLotStockRepository(db);
    sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(products, sessions);
    recordReceipt = RecordStockReceipt(
      storeRepo,
      products,
      movements,
      sessions,
      lotStock,
    );
    listLots = ListProductLotStock(products, lotStock, sessions);
  });

  tearDown(() async {
    await db.close();
  });

  test('SC-219-01 Drift saldo por lote tras ingreso', () async {
    final product = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Queso',
        salePriceClp: 2500,
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: product.id,
        quantity: 9,
        guideRef: 'GD-1',
        lotRef: 'LOT-9',
      ),
    );
    final lots = await listLots(storeId, product.id);
    expect(lots.single.quantity, 9);
    expect(lots.single.lotRef, 'LOT-9');
  });
}