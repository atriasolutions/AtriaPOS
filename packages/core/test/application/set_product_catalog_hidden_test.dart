import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryProductRepository repository;
  late CreateProduct createProduct;
  late SetProductCatalogHidden setHidden;
  late SearchProducts searchProducts;
  late ListStoreProducts listProducts;
  late AddCartLine addCartLine;
  late CreateCart createCart;
  late InMemoryCartRepository carts;
  late InMemoryShiftRepository shifts;

  setUp(() async {
    repository = InMemoryProductRepository();
    final sessions = InMemorySessionProvider.supervisor();
    carts = InMemoryCartRepository();
    shifts = InMemoryShiftRepository();
    await OpenShift(shifts)(storeId, 0);
    createProduct = CreateProduct(repository, sessions);
    setHidden = SetProductCatalogHidden(repository, sessions);
    searchProducts = SearchProducts(repository);
    listProducts = ListStoreProducts(repository, sessions);
    createCart = CreateCart(carts, shifts, sessions);
    addCartLine = AddCartLine(carts, repository, sessions);
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Pan hallulla',
        salePriceClp: 500,
        initialStock: 20,
        barcode: '7801111111111',
      ),
    );
  });

  test('SC-211-01 ocultar SKU excluye de búsqueda Vender', () async {
    final listed = await listProducts(storeId);
    final productId = listed.single.id;

    await setHidden(
      SetProductCatalogHiddenInput(
        storeId: storeId,
        productId: productId,
        catalogHidden: true,
      ),
    );

    expect(await searchProducts(storeId, 'hall'), isEmpty);
    expect(await searchProducts(storeId, '7801111111111'), isEmpty);
    final qr = listed.single.qrPayload!;
    expect(await searchProducts(storeId, qr), isEmpty);
    expect(await searchProducts(storeId, productId), isEmpty);
  });

  test('SC-211-02 oculto sigue en listado catálogo y findById', () async {
    final productId = (await listProducts(storeId)).single.id;

    await setHidden(
      SetProductCatalogHiddenInput(
        storeId: storeId,
        productId: productId,
        catalogHidden: true,
      ),
    );

    final listed = await listProducts(storeId);
    expect(listed, hasLength(1));
    expect(listed.single.catalogHidden, isTrue);
    final byId = await repository.findById(storeId, productId);
    expect(byId, isNotNull);
    expect(byId!.catalogHidden, isTrue);
  });

  test('SC-211-03 búsqueda con includeCatalogHidden encuentra ocultos', () async {
    final productId = (await listProducts(storeId)).single.id;
    await setHidden(
      SetProductCatalogHiddenInput(
        storeId: storeId,
        productId: productId,
        catalogHidden: true,
      ),
    );

    final withHidden = await searchProducts(
      storeId,
      'hall',
      excludeCatalogHidden: false,
    );
    expect(withHidden, hasLength(1));
  });

  test('SC-211-04 no se agrega al carrito por id si está oculto', () async {
    final productId = (await listProducts(storeId)).single.id;
    await setHidden(
      SetProductCatalogHiddenInput(
        storeId: storeId,
        productId: productId,
        catalogHidden: true,
      ),
    );
    final cart = await createCart(storeId);
    expect(
      () => addCartLine(
        AddCartLineInput(
          storeId: storeId,
          cartId: cart.id,
          productId: productId,
          quantity: 1,
        ),
      ),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('SC-211-05 requiere configurarCatalogo', () async {
    final productId = (await listProducts(storeId)).single.id;
    final setHiddenCajero = SetProductCatalogHidden(
      repository,
      InMemorySessionProvider.cajero(),
    );
    expect(
      () => setHiddenCajero(
        SetProductCatalogHiddenInput(
          storeId: storeId,
          productId: productId,
          catalogHidden: true,
        ),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });

  test('SC-211-06 mostrar de nuevo vuelve a búsqueda', () async {
    final productId = (await listProducts(storeId)).single.id;
    await setHidden(
      SetProductCatalogHiddenInput(
        storeId: storeId,
        productId: productId,
        catalogHidden: true,
      ),
    );
    await setHidden(
      SetProductCatalogHiddenInput(
        storeId: storeId,
        productId: productId,
        catalogHidden: false,
      ),
    );
    final results = await searchProducts(storeId, 'hall');
    expect(results, hasLength(1));
    expect(results.first.catalogHidden, isFalse);
  });
}