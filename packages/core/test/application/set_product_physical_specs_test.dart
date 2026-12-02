import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryProductRepository repository;
  late InMemorySessionProvider sessions;
  late CreateProduct createProduct;
  late SetProductPhysicalSpecs setSpecs;
  late AddCartLine addCartLine;
  late CreateCart createCart;
  late InMemoryCartRepository carts;
  late InMemoryShiftRepository shifts;

  setUp(() async {
    repository = InMemoryProductRepository();
    sessions = InMemorySessionProvider.supervisor();
    carts = InMemoryCartRepository();
    shifts = InMemoryShiftRepository();
    await OpenShift(shifts)(storeId, 0);
    createProduct = CreateProduct(repository, sessions);
    setSpecs = SetProductPhysicalSpecs(repository, sessions);
    createCart = CreateCart(carts, shifts, sessions);
    addCartLine = AddCartLine(carts, repository, sessions);
  });

  test('SC-218-01 persiste peso y dimensiones', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Harina',
        salePriceClp: 1200,
      ),
    );
    final updated = await setSpecs(
      SetProductPhysicalSpecsInput(
        storeId: storeId,
        productId: created.id,
        weightGrams: 1000,
        lengthCm: 30,
        widthCm: 20,
        heightCm: 10,
      ),
    );
    expect(updated.weightGrams, 1000);
    expect(updated.lengthCm, 30);
    expect(updated.widthCm, 20);
    expect(updated.heightCm, 10);

    final reloaded = await repository.findById(storeId, created.id);
    expect(reloaded?.weightGrams, 1000);
  });

  test('SC-218-02 rechaza medida negativa', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Aceite',
        salePriceClp: 2500,
      ),
    );
    expect(
      () => setSpecs(
        SetProductPhysicalSpecsInput(
          storeId: storeId,
          productId: created.id,
          weightGrams: -1,
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-218-03 puede limpiar medidas', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Arroz',
        salePriceClp: 1800,
        weightGrams: 500,
      ),
    );
    expect(created.weightGrams, 500);
    final cleared = await setSpecs(
      SetProductPhysicalSpecsInput(
        storeId: storeId,
        productId: created.id,
      ),
    );
    expect(cleared.weightGrams, isNull);
    expect(cleared.lengthCm, isNull);
  });

  test('SC-218-04 sin permiso configurarCatalogo', () async {
  final supervisor = InMemorySessionProvider.supervisor();
    final createAsSupervisor = CreateProduct(repository, supervisor);
    final created = await createAsSupervisor(
      const CreateProductInput(
        storeId: storeId,
        name: 'Pan',
        salePriceClp: 600,
      ),
    );
    final cajeroSessions = InMemorySessionProvider.cajero();
    final denied = SetProductPhysicalSpecs(repository, cajeroSessions);
    expect(
      () => denied(
        SetProductPhysicalSpecsInput(
          storeId: storeId,
          productId: created.id,
          weightGrams: 100,
        ),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });

  test('SC-218-05 peso no altera venta por unidades', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Caja',
        salePriceClp: 3000,
        initialStock: 5,
        weightGrams: 2500,
      ),
    );
    final cart = await createCart(storeId);
    final updated = await addCartLine(
      AddCartLineInput(
        storeId: storeId,
        cartId: cart.id,
        productId: created.id,
        quantity: 2,
      ),
    );
    final line = updated.lines.single;
    expect(line.quantity, 2);
    expect(line.unitPriceClp, 3000);
    expect(line.lineTotalClp, 6000);
  });
}