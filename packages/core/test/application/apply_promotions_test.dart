import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryCartRepository carts;
  late InMemoryProductRepository products;
  late InMemoryShiftRepository shifts;
  late InMemorySessionProvider sessions;
  late CreateProduct createProduct;
  late CreateCart createCart;
  late AddCartLine addCartLine;
  late GetCart getCart;
  late ApplyPromotions applyPromotions;

  setUp(() {
    carts = InMemoryCartRepository();
    products = InMemoryProductRepository();
    shifts = InMemoryShiftRepository();
    sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(products, sessions);
    createCart = CreateCart(carts, shifts, sessions);
    addCartLine = AddCartLine(carts, products, sessions);
    getCart = GetCart(carts, sessions);
    applyPromotions = ApplyPromotions(carts, sessions);
  });

  Future<({String cartId, String lineId})> singleLineCart({
    int price = 1000,
    int qty = 2,
  }) async {
    final product = await createProduct(
      CreateProductInput(
        storeId: storeId,
        name: 'Item',
        salePriceClp: price,
        initialStock: 50,
      ),
    );
    await OpenShift(shifts)(storeId, 0);
    final cart = await createCart(storeId);
    final updated = await addCartLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: product.id,
        quantity: qty,
      ),
    );
    return (cartId: cart.id, lineId: updated.lines.single.lineId);
  }

  test('SC-177-01 descuento 10 % por línea', () async {
    final ctx = await singleLineCart(price: 1000, qty: 2);
    await applyPromotions(
      ApplyPromotionsInput(
        storeId: storeId,
        cartId: ctx.cartId,
        promotions: [
          ApplyLinePromotionInput(
            lineId: ctx.lineId,
            spec: LinePercentPromotionSpec(
              promoId: 'pct10',
              percent: 10,
            ),
          ),
        ],
      ),
    );
    final view = await getCart(storeId, ctx.cartId);
    final line = view.cart.lines.single;
    expect(line.discountClp, 200);
    expect(line.promoId, 'pct10');
    expect(view.totalClp, 1800);
  });

  test('SC-177-02 pack 2x1 misma línea', () async {
    final ctx = await singleLineCart(price: 1000, qty: 3);
    await applyPromotions(
      ApplyPromotionsInput(
        storeId: storeId,
        cartId: ctx.cartId,
        promotions: [
          ApplyLinePromotionInput(
            lineId: ctx.lineId,
            spec: PackNxMPromotionSpec(
              promoId: 'pack2x1',
              nPaid: 2,
              mFree: 1,
            ),
          ),
        ],
      ),
    );
    final view = await getCart(storeId, ctx.cartId);
    expect(view.cart.lines.single.discountClp, 1000);
    expect(view.totalClp, 2000);
  });

  test('SC-177-03 porcentaje fuera de rango', () async {
    final ctx = await singleLineCart();
    expect(
      () => applyPromotions(
        ApplyPromotionsInput(
          storeId: storeId,
          cartId: ctx.cartId,
          promotions: [
            ApplyLinePromotionInput(
              lineId: ctx.lineId,
              spec: LinePercentPromotionSpec(
                promoId: 'bad',
                percent: 60,
              ),
            ),
          ],
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-177-04 cajero no puede aplicar promo', () async {
    final ctx = await singleLineCart();
    sessions.setSession(
      AuthSession(
        userId: 'usr_cajero',
        role: UserRole.cajero,
        expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
      ),
    );
    expect(
      () => applyPromotions(
        ApplyPromotionsInput(
          storeId: storeId,
          cartId: ctx.cartId,
          promotions: [
            ApplyLinePromotionInput(
              lineId: ctx.lineId,
              spec: LinePercentPromotionSpec(
                promoId: 'pct10',
                percent: 10,
              ),
            ),
          ],
        ),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });
}