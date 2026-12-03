import 'package:adapters/adapters.dart';
import 'package:core/atria_pos_core.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import 'support/drift_seed_seller.dart';

void main() {
  const storeId = 't1';

  test('SC-244-01 factory replay expone SiiCertReplayDteGateway', () {
    final sales = InMemorySaleRepository();
    final certs = InMemoryCertificateStore()
      ..info = CertificateInfo(
        subject: 'CN=Test',
        validFrom: DateTime.now().toUtc().subtract(const Duration(days: 1)),
        validTo: DateTime.now().toUtc().add(const Duration(days: 30)),
        status: CertificateStatus.valido,
      );
    final gateway = createDteGateway(
      sales: sales,
      mode: DteGatewayMode.replay,
      certificateStoreForReplay: certs,
      replayScenario: SiiReplayScenario.success,
    );
    expect(gateway, isA<SiiCertReplayDteGateway>());
  });

  test('SC-244-01b factory fake por defecto', () {
    final gateway = createDteGateway(
      sales: InMemorySaleRepository(),
      mode: DteGatewayMode.fake,
    );
    expect(gateway, isA<FakeDteGateway>());
  });

  test('SC-244-02 checkout con factory replay → EMITIDA sin red SII', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());
    final products = DriftProductRepository(db);
    final sales = DriftSaleRepository(db);
    final movements = DriftStockMovementRepository(db);
    final shifts = DriftShiftRepository(db);
    final dteQueue = DriftDteQueueRepository(db);
    final carts = InMemoryCartRepository();
    final collaborators = DriftCollaboratorRepository(db);
    await driftSeedDefaultSeller(collaborators, storeId);
    final sessions = InMemorySessionProvider.supervisor();
    final certs = InMemoryCertificateStore()
      ..info = CertificateInfo(
        subject: 'CN=Test',
        validFrom: DateTime.now().toUtc().subtract(const Duration(days: 1)),
        validTo: DateTime.now().toUtc().add(const Duration(days: 30)),
        status: CertificateStatus.valido,
      );
    final dte = createDteGateway(
      sales: sales,
      mode: DteGatewayMode.replay,
      database: db,
      certificateStoreForReplay: certs,
      replayScenario: SiiReplayScenario.success,
    );
    final createProduct = CreateProduct(products, sessions);
    final openShift = OpenShift(shifts);
    final createCart = CreateCart(carts, shifts, sessions);
    final addCartLine = AddCartLine(carts, products, sessions);
    final confirmCheckout = ConfirmCheckout(
      carts,
      products,
      sales,
      movements,
      shifts,
      collaborators,
      InMemoryStoreRepository(),
      dte,
      dteQueue,
      sessions,
    );

    await openShift(storeId, 0);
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
    final checkout = await confirmCheckout(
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
    expect(checkout.dteStatus, DteStatus.emitida);
    expect(checkout.folio, isNotNull);
    expect(await dteQueue.listPending(storeId), isEmpty);
  });
}