import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

import '../support/collaborator_fixtures.dart';

void main() {
  const storeId = 't1';
  late InMemoryStoreRepository stores;
  late InMemoryProductRepository products;
  late InMemoryStockMovementRepository movements;
  late InMemoryProductLotStockRepository lotStock;
  late InMemoryCartRepository carts;
  late InMemorySaleRepository sales;
  late InMemoryShiftRepository shifts;
  late InMemoryCollaboratorRepository collaborators;
  late InMemorySessionProvider sessions;
  late RecordStockReceipt recordReceipt;
  late CreateProduct createProduct;
  late CreateCart createCart;
  late AddCartLine addCartLine;
  late ConfirmCheckout confirmCheckout;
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
    carts = InMemoryCartRepository();
    sales = InMemorySaleRepository();
    shifts = InMemoryShiftRepository();
    collaborators = InMemoryCollaboratorRepository();
    await seedDefaultSeller(collaborators, storeId);
    sessions = InMemorySessionProvider.supervisor();
    await OpenShift(shifts)(storeId, 0);
    createProduct = CreateProduct(products, sessions);
    recordReceipt = RecordStockReceipt(
      stores,
      products,
      movements,
      sessions,
      lotStock,
    );
    createCart = CreateCart(carts, shifts, sessions);
    addCartLine = AddCartLine(carts, products, sessions);
    confirmCheckout = ConfirmCheckout(
      carts,
      products,
      sales,
      movements,
      shifts,
      collaborators,
      stores,
      FakeDteGateway(),
      InMemoryDteQueueRepository(),
      sessions,
      null,
      null,
      lotStock,
    );
    listLotStock = ListProductLotStock(products, lotStock, sessions);
  });

  Future<String> productWithLots() async {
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
    return p.id;
  }

  test('SC-220-01 checkout FEFO agota lote que vence antes', () async {
    final productId = await productWithLots();
    final cart = await createCart(storeId);
    await addCartLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: productId,
        quantity: 7,
      ),
    );
    await confirmCheckout(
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
    final lots = await listLotStock(storeId, productId);
    expect(lots, hasLength(1));
    expect(lots.single.lotRef, 'L-LATE');
    expect(lots.single.quantity, 3);
    final audit = await movements.listByProduct(storeId, productId);
    final ventas = audit.where((m) => m.reason == StockAdjustmentReason.venta).toList();
    expect(ventas, hasLength(2));
    expect(ventas[0].lotRef, 'L-EARLY');
    expect(ventas[0].delta, -6);
    expect(ventas[1].lotRef, 'L-LATE');
    expect(ventas[1].delta, -1);
  });

  test('SC-220-02 sin stock por lote suficiente rechaza', () async {
    final productId = await productWithLots();
    final cart = await createCart(storeId);
    await addCartLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: productId,
        quantity: 11,
      ),
    );
    await expectLater(
      confirmCheckout(
        ConfirmCheckoutInput(
          storeId: storeId,
          cartId: cart.id,
          sellerCode: 'V01',
          payments: const [
            CheckoutPaymentInput(
              method: PaymentMethod.efectivo,
              amountClp: 8800,
            ),
          ],
          changeClp: 0,
        ),
      ),
      throwsA(isA<InsufficientStockFailure>()),
    );
  });

  test('SC-220-03 SKU sin lotes activos checkout normal', () async {
    final p = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 10,
      ),
    );
    final cart = await createCart(storeId);
    await addCartLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: p.id,
        quantity: 2,
      ),
    );
    await confirmCheckout(
      ConfirmCheckoutInput(
        storeId: storeId,
        cartId: cart.id,
        sellerCode: 'V01',
        payments: const [
          CheckoutPaymentInput(method: PaymentMethod.efectivo, amountClp: 1000),
        ],
        changeClp: 0,
      ),
    );
    final lots = await listLotStock(storeId, p.id);
    expect(lots, isEmpty);
    final audit = await movements.listByProduct(storeId, p.id);
    expect(audit.where((m) => m.reason == StockAdjustmentReason.venta), hasLength(1));
    expect(audit.first.lotRef, isNull);
  });
}