import 'dart:typed_data';

import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

import '../support/test_image_bytes.dart';

void main() {
  const storeId = 't1';
  late InMemoryProductRepository products;
  late InMemoryProductPhotoStorage photos;
  late CreateProduct createProduct;
  late SetProductPhoto setPhoto;
  late ClearProductPhoto clearPhoto;
  late GetProductPhotoBytes getBytes;

  setUp(() async {
    products = InMemoryProductRepository();
    photos = InMemoryProductPhotoStorage();
    final sessions = InMemorySessionProvider.supervisor();
    createProduct = CreateProduct(products, sessions);
    setPhoto = SetProductPhoto(products, photos, sessions);
    clearPhoto = ClearProductPhoto(products, photos, sessions);
    getBytes = GetProductPhotoBytes(products, photos);
    await createProduct(
      const CreateProductInput(
        storeId: storeId,
        name: 'Con foto',
        salePriceClp: 500,
      ),
    );
  });

  Future<ProductId> productId() async {
    final list = await products.listByStore(storeId);
    return list.single.id;
  }

  test('SC-216-01 guardar foto persiste ruta y bytes', () async {
    final id = await productId();
    final updated = await setPhoto(
      SetProductPhotoInput(
        storeId: storeId,
        productId: id,
        imageBytes: kTestPngBytes,
      ),
    );
    expect(updated.photoLocalPath, isNotNull);
    expect(updated.photoLocalPath, contains('product-photos'));
    final bytes = await getBytes(storeId, id);
    expect(bytes, kTestPngBytes);
  });

  test('SC-216-02 formato inválido rechazado', () async {
    final id = await productId();
    expect(
      () => setPhoto(
        SetProductPhotoInput(
          storeId: storeId,
          productId: id,
          imageBytes: [0, 1, 2, 3],
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-216-03 quitar foto borra referencia', () async {
    final id = await productId();
    await setPhoto(
      SetProductPhotoInput(
        storeId: storeId,
        productId: id,
        imageBytes: kTestPngBytes,
      ),
    );
    final cleared = await clearPhoto(
      ClearProductPhotoInput(storeId: storeId, productId: id),
    );
    expect(cleared.photoLocalPath, isNull);
    expect(
      () => getBytes(storeId, id),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('SC-216-04 excede tamaño máximo', () async {
    final id = await productId();
    final huge = Uint8List(ProductPhotoPolicy.maxBytes + 1);
    huge[0] = 0x89;
    huge[1] = 0x50;
    huge[2] = 0x4E;
    huge[3] = 0x47;
    expect(
      () => setPhoto(
        SetProductPhotoInput(
          storeId: storeId,
          productId: id,
          imageBytes: huge,
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-216-05 cajero sin permiso', () async {
    final id = await productId();
    final denied = SetProductPhoto(
      products,
      photos,
      InMemorySessionProvider.cajero(),
    );
    expect(
      () => denied(
        SetProductPhotoInput(
          storeId: storeId,
          productId: id,
          imageBytes: kTestPngBytes,
        ),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });
}