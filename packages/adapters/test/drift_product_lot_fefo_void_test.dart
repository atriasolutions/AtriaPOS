import 'package:adapters/adapters.dart';
import 'package:core/atria_pos_core.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'support/drift_seed_seller.dart';

void main() {
  const storeId = 't1';

  test('SC-230 drift: anulación restaura saldos por lote', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    final products = DriftProductRepository(db);
    final movements = DriftStockMovementRepository(db);
    final sales = DriftSaleRepository(db);
    final shifts = DriftShiftRepository(db);
    final collaborators = DriftCollaboratorRepository(db);
    final lotStock = DriftProductLotStockRepository(db);
    final carts = InMemoryCartRepository();
    final dteQueue = InMemoryDteQueueRepository();
    final sessions = InMemorySessionProvider.supervisor();
    await driftSeedDefaultSeller(collaborators, storeId);
    final storeRepo = DriftStoreRepository(db);
    await storeRepo.save(
      Store.create(
        id: storeId,
        rutRaw: '76123456-0',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    await OpenShift(shifts)(storeId, 0);
    final createProduct = CreateProduct(products, sessions);
    final recordReceipt = RecordStockReceipt(
      storeRepo,
      products,
      movements,
      sessions,
      lotStock,
    );
    final p = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Yogurt',
        salePriceClp: 800,
        initialStock: 0,
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: p.id,
        quantity: 4,
        guideRef: 'G-1',
        lotRef: 'L-LATE',
        lotExpiry: DateTime.utc(2027, 8, 1),
      ),
    );
    await recordReceipt(
      RecordStockReceiptInput(
        storeId: storeId,
        productId: p.id,
        quantity: 6,
        guideRef: 'G-2',
        lotRef: 'L-EARLY',
        lotExpiry: DateTime.utc(2027, 2, 1),
      ),
    );
    final confirmCheckout = ConfirmCheckout(
      carts,
      products,
      sales,
      movements,
      shifts,
      collaborators,
      storeRepo,
      FakeDteGateway(mode: FakeDteMode.rechazadaSii),
      dteQueue,
      sessions,
      null,
      null,
      lotStock,
    );
    final cart = await CreateCart(carts, shifts, sessions)(storeId);
    await AddCartLine(carts, products, sessions)(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: p.id,
        quantity: 7,
      ),
    );
    final checkout = await confirmCheckout(
      ConfirmCheckoutInput(
        storeId: storeId,
        cartId: cart.id,
        sellerCode: 'V01',
        payments: const [
          CheckoutPaymentInput(method: PaymentMethod.efectivo, amountClp: 5600),
        ],
        changeClp: 0,
      ),
    );
    await VoidSale(
      sales,
      products,
      movements,
      shifts,
      dteQueue,
      sessions,
      lotStock,
    )(storeId, checkout.saleId);

    final lots = await ListProductLotStock(products, lotStock, sessions)(
      storeId,
      p.id,
    );
    expect(lots, hasLength(2));
    final byRef = {for (final l in lots) l.lotRef: l};
    expect(byRef['L-EARLY']!.quantity, 6);
    expect(byRef['L-LATE']!.quantity, 4);
    final stock = await products.findById(storeId, p.id);
    expect(stock!.stock, 10);
  });
}
