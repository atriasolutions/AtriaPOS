@Tags(['complement'])
library;

import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

import '../support/collaborator_fixtures.dart';

void main() {
  const storeId = 't1';

  late InMemoryCartRepository carts;
  late InMemoryProductRepository products;
  late InMemorySaleRepository sales;
  late InMemoryStockMovementRepository movements;
  late InMemoryShiftRepository shifts;
  late InMemoryDteQueueRepository dteQueue;
  late InMemoryCollaboratorRepository collaborators;
  late InMemorySessionProvider sessions;
  late OpenShift openShift;
  late CreateProduct createProduct;
  late CreateCart createCart;
  late AddCartLine addCartLine;

  setUp(() async {
    carts = InMemoryCartRepository();
    products = InMemoryProductRepository();
    sales = InMemorySaleRepository();
    movements = InMemoryStockMovementRepository();
    shifts = InMemoryShiftRepository();
    dteQueue = InMemoryDteQueueRepository();
    collaborators = InMemoryCollaboratorRepository();
    sessions = InMemorySessionProvider.supervisor();
    openShift = OpenShift(shifts);
    createProduct = CreateProduct(products, sessions);
    createCart = CreateCart(carts, shifts, sessions);
    addCartLine = AddCartLine(carts, products, sessions);
    await seedDefaultSeller(collaborators, storeId);
    await openShift(storeId, 0);
  });

  test('SC-246-01 checkout EMITIDA publica evento complemento', () async {
    final recording = RecordingSaleEmittedComplementPort();
    final checkout = ConfirmCheckout(
      carts,
      products,
      sales,
      movements,
      shifts,
      collaborators,
      InMemoryStoreRepository(),
      FakeDteGateway(),
      dteQueue,
      sessions,
      null,
      null,
      null,
      recording,
    );
    final product = await createProduct(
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
        productId: product.id,
        quantity: 1,
      ),
    );
    final result = await checkout(
      ConfirmCheckoutInput(
        storeId: storeId,
        cartId: cart.id,
        sellerCode: 'V01',
        payments: const [
          CheckoutPaymentInput(
            method: PaymentMethod.efectivo,
            amountClp: 500,
          ),
        ],
        changeClp: 0,
      ),
    );
    expect(result.dteStatus, DteStatus.emitida);
    expect(recording.events, hasLength(1));
    expect(recording.events.single.saleId, result.saleId);
    expect(recording.events.single.folio, isNotNull);
  });

  test('SC-246-02 fallo complemento no bloquea venta emitida', () async {
    final checkout = ConfirmCheckout(
      carts,
      products,
      sales,
      movements,
      shifts,
      collaborators,
      InMemoryStoreRepository(),
      FakeDteGateway(),
      dteQueue,
      sessions,
      null,
      null,
      null,
      FailingSaleEmittedComplementPort(),
    );
    final product = await createProduct(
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
        productId: product.id,
        quantity: 1,
      ),
    );
    final result = await checkout(
      ConfirmCheckoutInput(
        storeId: storeId,
        cartId: cart.id,
        sellerCode: 'V01',
        payments: const [
          CheckoutPaymentInput(
            method: PaymentMethod.efectivo,
            amountClp: 500,
          ),
        ],
        changeClp: 0,
      ),
    );
    expect(result.dteStatus, DteStatus.emitida);
  });
}