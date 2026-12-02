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
  late InMemoryDteQueueRepository dteQueue;
  late InMemorySessionProvider sessions;
  late RecordStockReceipt recordReceipt;
  late CreateProduct createProduct;
  late CreateCart createCart;
  late AddCartLine addCartLine;
  late ConfirmCheckout confirmCheckout;
  late ListProductLotStock listLotStock;
  late VoidSale voidSale;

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
    dteQueue = InMemoryDteQueueRepository();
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
      FakeDteGateway(mode: FakeDteMode.rechazadaSii),
      dteQueue,
      sessions,
      null,
      null,
      lotStock,
    );
    listLotStock = ListProductLotStock(products, lotStock, sessions);
    voidSale = VoidSale(
      sales,
      products,
      movements,
      shifts,
      dteQueue,
      sessions,
      lotStock,
    );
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

  Future<SaleId> checkoutQty(String productId, int quantity) async {
    final cart = await createCart(storeId);
    await addCartLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: productId,
        quantity: quantity,
      ),
    );
    final result = await confirmCheckout(
      ConfirmCheckoutInput(
        storeId: storeId,
        cartId: cart.id,
        sellerCode: 'V01',
        payments: [
          CheckoutPaymentInput(
            method: PaymentMethod.efectivo,
            amountClp: 800 * quantity,
          ),
        ],
        changeClp: 0,
      ),
    );
    return result.saleId;
  }

  test('SC-230-01 anulación restaura tramos FEFO', () async {
    final productId = await productWithLots();
    final saleId = await checkoutQty(productId, 7);
    await voidSale(storeId, saleId);
    final lots = await listLotStock(storeId, productId);
    expect(lots, hasLength(2));
    final byRef = {for (final l in lots) l.lotRef: l};
    expect(byRef['L-EARLY']!.quantity, 6);
    expect(byRef['L-LATE']!.quantity, 4);
    final product = await products.findById(storeId, productId);
    expect(product!.stock, 10);
  });

  test('SC-230-02 SKU sin lotes: anulación solo stock global', () async {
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
    final sale = await confirmCheckout(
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
    await voidSale(storeId, sale.saleId);
    expect(await listLotStock(storeId, p.id), isEmpty);
    final product = await products.findById(storeId, p.id);
    expect(product!.stock, 10);
  });
}
