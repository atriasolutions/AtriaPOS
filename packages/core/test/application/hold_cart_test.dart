import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryCartRepository carts;
  late InMemoryProductRepository products;
  late InMemoryShiftRepository shifts;
  late InMemorySessionProvider sessions;
  late CreateCart createCart;
  late AddCartLine addLine;
  late HoldCart holdCart;
  late ResumeHeldCart resumeHeld;
  late ListHeldCarts listHeld;
  late CloseShift closeShift;

  setUp(() async {
    carts = InMemoryCartRepository();
    products = InMemoryProductRepository();
    shifts = InMemoryShiftRepository();
    sessions = InMemorySessionProvider.supervisor();
    createCart = CreateCart(carts, shifts, sessions);
    addLine = AddCartLine(carts, products, sessions);
    holdCart = HoldCart(carts, shifts, sessions);
    resumeHeld = ResumeHeldCart(carts, shifts, sessions);
    listHeld = ListHeldCarts(carts, shifts, sessions);
    closeShift = CloseShift(
      shifts,
      InMemorySaleRepository(),
      InMemoryShiftCashMovementRepository(),
      sessions,
      null,
      carts,
    );
    await products.save(
      Product.create(
        id: 'p1',
        storeId: storeId,
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 20,
      ),
    );
  });

  Future<Cart> cartWithLine() async {
    await OpenShift(shifts)(storeId, 0);
    final cart = await createCart(storeId);
    return addLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: 'p1',
        quantity: 1,
      ),
    );
  }

  test('SC-231-01 hold lista y retoma', () async {
    final cart = await cartWithLine();
    final held = await holdCart(storeId, cart.id, label: 'Rompefila');
    expect(held.status, CartStatus.held);
    expect(held.holdLabel, 'Rompefila');
    final listed = await listHeld(storeId);
    expect(listed, hasLength(1));
    expect(listed.single.id, cart.id);
    final opened = await resumeHeld(storeId, cart.id);
    expect(opened.status, CartStatus.open);
    expect(opened.lines, hasLength(1));
    expect(await listHeld(storeId), isEmpty);
  });

  test('SC-231-02 tope 3 por turno', () async {
    await OpenShift(shifts)(storeId, 0);
    for (var i = 0; i < 3; i++) {
      final cart = await createCart(storeId);
      await addLine(
        AddCartLineInput(
          storeId: storeId,
          cartId: cart.id,
          productId: 'p1',
          quantity: 1,
        ),
      );
      await holdCart(storeId, cart.id, label: 'c$i');
    }
    final extra = await createCart(storeId);
    await addLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: extra.id,
        productId: 'p1',
        quantity: 1,
      ),
    );
    expect(
      () => holdCart(storeId, extra.id),
      throwsA(isA<ConflictFailure>()),
    );
  });

  test('SC-231-03 carro vacío no se deja en espera', () async {
    await OpenShift(shifts)(storeId, 0);
    final cart = await createCart(storeId);
    expect(
      () => holdCart(storeId, cart.id),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-231-04 cierre de turno descarta held', () async {
    final cart = await cartWithLine();
    await holdCart(storeId, cart.id, label: 'Mesa');
    final shift = await shifts.findOpenByStore(storeId);
    await closeShift(storeId, shift!.id, 0);
    expect(await carts.listHeldByShift(storeId, shift.id), isEmpty);
    final stored = await carts.findById(storeId, cart.id);
    expect(stored!.status, CartStatus.discarded);
    await OpenShift(shifts)(storeId, 0);
    expect(
      () => resumeHeld(storeId, cart.id),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-231-05 held no admite líneas', () async {
    final cart = await cartWithLine();
    await holdCart(storeId, cart.id);
    expect(
      () => addLine(
        AddCartLineInput(
          storeId: storeId,
          cartId: cart.id,
          productId: 'p1',
          quantity: 1,
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });
}
