import 'package:adapters/adapters.dart';
import 'package:core/atria_pos_core.dart';
import 'package:drift/native.dart';
import 'package:test/test.dart';

import '../../core/test/support/test_image_bytes.dart';

void main() {
  const storeId = 't1';
  late AppDatabase db;
  late DriftProductRepository repository;
  late CreateProduct createProduct;
  late SearchProducts searchProducts;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftProductRepository(db);
    final sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(repository, sessions);
    searchProducts = SearchProducts(repository);
  });

  tearDown(() async {
    await db.close();
  });

  test('SC-235-05 Drift persiste PLU y búsqueda exacta', () async {
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Harina',
        salePriceClp: 800,
        shortPlu: 'HAR-1',
      ),
    );
    final results = await searchProducts(storeId, 'har-1');
    expect(results, hasLength(1));
    expect(results.first.shortPlu, 'HAR-1');
    final row = await repository.findById(storeId, results.first.id);
    expect(row?.shortPlu, 'HAR-1');
  });

  test('persiste producto y búsqueda por texto', () async {
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Pan hallulla',
        salePriceClp: 500,
        initialStock: 20,
      ),
    );
    final results = await searchProducts(storeId, 'hall');
    expect(results, hasLength(1));
    expect(results.first.stock, 20);
  });

  test('SC-211-01 oculto no aparece en búsqueda Drift', () async {
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'SKU oculto',
        salePriceClp: 100,
        initialStock: 1,
      ),
    );
    final setHidden = SetProductCatalogHidden(
      repository,
      InMemorySessionProvider.supervisor(),
    );
    await setHidden(
      SetProductCatalogHiddenInput(
        storeId: storeId,
        productId: created.id,
        catalogHidden: true,
      ),
    );
    expect(await searchProducts(storeId, 'oculto'), isEmpty);
    final byId = await repository.findById(storeId, created.id);
    expect(byId?.catalogHidden, isTrue);
  });

  test('SC-216-01 Drift persiste photoLocalPath', () async {
    final photos = InMemoryProductPhotoStorage();
    final setPhoto = SetProductPhoto(
      repository,
      photos,
      InMemorySessionProvider.supervisor(),
    );
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Foto drift',
        salePriceClp: 100,
      ),
    );
    await setPhoto(
      SetProductPhotoInput(
        storeId: storeId,
        productId: created.id,
        imageBytes: kTestPngBytes,
      ),
    );
    final reloaded = await repository.findById(storeId, created.id);
    expect(reloaded?.photoLocalPath, isNotNull);
  });

  test('SC-218-01 Drift persiste peso y dimensiones', () async {
    final setSpecs = SetProductPhysicalSpecs(
      repository,
      InMemorySessionProvider.supervisor(),
    );
    final created = await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Paquete',
        salePriceClp: 900,
      ),
    );
    await setSpecs(
      SetProductPhysicalSpecsInput(
        storeId: storeId,
        productId: created.id,
        weightGrams: 450,
        lengthCm: 12,
        widthCm: 8,
        heightCm: 5,
      ),
    );
    final reloaded = await repository.findById(storeId, created.id);
    expect(reloaded?.weightGrams, 450);
    expect(reloaded?.lengthCm, 12);
  });

  test('barcode duplicado → CONFLICTO vía caso de uso', () async {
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
}