import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryProductRepository repository;
  late CreateProduct createProduct;

  setUp(() {
    repository = InMemoryProductRepository();
    final sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(repository, sessions);
  });

  test('SC-191-03 sin store repo permite crear sin barcode', () async {
    final product = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Sin politica',
        salePriceClp: 100,
      ),
    );
    expect(product.barcode, isNull);
  });

  test('SC-010-QR-02 create sin QR cuando generateProductQr es false', () async {
    final product = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Sin QR',
        salePriceClp: 990,
        generateProductQr: false,
      ),
    );
    expect(product.qrPayload, isNull);
  });

  test('SC-197-01 crea producto con umbral stock bajo opcional', () async {
    final product = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Atún',
        salePriceClp: 1200,
        lowStockThreshold: 8,
      ),
    );
    expect(product.lowStockThreshold, 8);
    final loaded = await repository.findById(storeId, product.id);
    expect(loaded?.lowStockThreshold, 8);
  });

  test('SC-194-01 crea producto con marca opcional', () async {
    final product = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Leche entera 1L',
        salePriceClp: 1200,
        brand: 'Colun',
      ),
    );
    expect(product.brand, 'Colun');
  });

  test('SC-010-01 crea producto válido con stock inicial', () async {
    final product = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Pan hallulla',
        salePriceClp: 500,
        initialStock: 20,
      ),
    );
    expect(product.stock, 20);
    expect(product.name, 'Pan hallulla');
    final loaded = await repository.findById(storeId, product.id);
    expect(loaded, isNotNull);
  });

  test('SC-010-02 precio inválido → VALIDACION', () async {
    expect(
      () => createProduct(
        const CreateProductInput(
          storeId: storeId,
          name: 'X',
          salePriceClp: 0,
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-010-03 barcode duplicado → CONFLICTO', () async {
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'A',
        salePriceClp: 100,
        barcode: '7801234567890',
      ),
    );
    expect(
      () => createProduct(
        const CreateProductInput(
          storeId: storeId,
          name: 'B',
          salePriceClp: 200,
          barcode: '7801234567890',
        ),
      ),
      throwsA(isA<ConflictFailure>()),
    );
  });

  group('SC-191-02 barcode obligatorio por tienda', () {
    late InMemoryStoreRepository stores;
    late InMemorySessionProvider sessions;

    setUp(() {
      stores = InMemoryStoreRepository();
      sessions = InMemorySessionProvider.supervisor();
    });

    test('rechaza sin barcode', () async {
      var store = Store.create(
        id: storeId,
        rutRaw: '76123456-0',
        legalName: 'Demo',
        businessLine: 'Retail',
      );
      store = store.withOperationalOverrides(
        const StoreOperationalOverrides(barcodeRequired: true),
      );
      await stores.save(store);
      final withPolicy = CreateProduct(repository, sessions, stores);
      await expectLater(
        withPolicy(
          const CreateProductInput(
            storeId: storeId,
            name: 'Falta barcode',
            salePriceClp: 100,
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('acepta con barcode', () async {
      var store = Store.create(
        id: storeId,
        rutRaw: '76123456-0',
        legalName: 'Demo',
        businessLine: 'Retail',
      );
      store = store.withOperationalOverrides(
        const StoreOperationalOverrides(barcodeRequired: true),
      );
      await stores.save(store);
      final withPolicy = CreateProduct(repository, sessions, stores);
      final product = await withPolicy(
        const CreateProductInput(
          storeId: storeId,
          name: 'Con barcode',
          salePriceClp: 100,
          barcode: '7801234567890',
        ),
      );
      expect(product.barcode, '7801234567890');
    });
  });
}