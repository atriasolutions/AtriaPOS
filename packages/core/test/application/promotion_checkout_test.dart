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
  late InMemoryCollaboratorRepository collaborators;
  late InMemorySessionProvider sessions;
  late ConfirmCheckout confirmCheckout;
  late ApplyPromotions applyPromotions;
  late CreateProduct createProduct;
  late CreateCart createCart;
  late AddCartLine addCartLine;

  setUp(() async {
    carts = InMemoryCartRepository();
    products = InMemoryProductRepository();
    sales = InMemorySaleRepository();
    movements = InMemoryStockMovementRepository();
    shifts = InMemoryShiftRepository();
    collaborators = InMemoryCollaboratorRepository();
    sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(products, sessions);
    createCart = CreateCart(carts, shifts, sessions);
    addCartLine = AddCartLine(carts, products, sessions);
    applyPromotions = ApplyPromotions(carts, sessions);
    await seedDefaultSeller(collaborators, storeId);
    confirmCheckout = ConfirmCheckout(
      carts,
      products,
      sales,
      movements,
      shifts,
      collaborators,
      InMemoryStoreRepository(),
      FakeDteGateway(),
      InMemoryDteQueueRepository(),
      sessions,
    );
    await OpenShift(shifts)(storeId, 0);
  });

  test('SC-177-05 checkout con total post-descuento', () async {
    final product = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 10,
      ),
    );
    final cart = await createCart(storeId);
    final withLine = await addCartLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: product.id,
        quantity: 2,
      ),
    );
    final lineId = withLine.lines.single.lineId;
    await applyPromotions(
      ApplyPromotionsInput(
        storeId: storeId,
        cartId: cart.id,
        promotions: [
          ApplyLinePromotionInput(
            lineId: lineId,
            spec: LinePercentPromotionSpec(
              promoId: 'pct20',
              percent: 20,
            ),
          ),
        ],
      ),
    );
    final result = await confirmCheckout(
      ConfirmCheckoutInput(
        storeId: storeId,
        cartId: cart.id,
        sellerCode: '',
        payments: const [
          CheckoutPaymentInput(
            method: PaymentMethod.efectivo,
            amountClp: 1000,
          ),
        ],
        changeClp: 200,
      ),
    );
    expect(result.totalClp, 800);
    final stored = await sales.findById(storeId, result.saleId);
    expect(stored!.lines.single.discountClp, 200);
    expect(stored.lines.single.promoId, 'pct20');
  });
}