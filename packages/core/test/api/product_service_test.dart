import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:test/test.dart';

import '../support/test_image_bytes.dart';

void main() {
  const storeId = 't1';
  late ProductService service;

  setUp(() {
    service = ProductService();
  });

  test('createProduct 201 alineado API-001', () async {
    final result = await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Pan hallulla',
        salePriceClp: 500,
        initialStock: 20,
      ),
    );
    expect(result, isA<ApiSuccess<ProductResponse>>());
    final success = result as ApiSuccess<ProductResponse>;
    expect(success.statusCode, 201);
    expect(success.data.stock, 20);
  });

  test('createProduct precio inválido → 400 VALIDACION', () async {
    final result = await service.createProduct(
      storeId,
      const CreateProductRequest(name: 'X', salePriceClp: 0),
    );
    expect(result, isA<ApiFailure<ProductResponse>>());
    final failure = result as ApiFailure<ProductResponse>;
    expect(failure.statusCode, 400);
    expect(failure.error.code, 'VALIDACION');
  });

  test('createProduct barcode duplicado → 409 CONFLICTO SC-010-03', () async {
    await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'A',
        salePriceClp: 100,
        barcode: '7801234567890',
      ),
    );
    final result = await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'B',
        salePriceClp: 200,
        barcode: '7801234567890',
      ),
    );
    expect(result, isA<ApiFailure<ProductResponse>>());
    final failure = result as ApiFailure<ProductResponse>;
    expect(failure.statusCode, 409);
    expect(failure.error.code, 'CONFLICTO');
  });

  test('SC-197-API-01 create persiste lowStockThreshold en alertas', () async {
    final repo = InMemoryProductRepository();
    final createService = ProductService(
      repository: repo,
      sessionProvider: InMemorySessionProvider.supervisor(),
    );
    final created = await createService.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Galletas',
        salePriceClp: 600,
        initialStock: 4,
        lowStockThreshold: 12,
      ),
    );
    expect(created, isA<ApiSuccess<ProductResponse>>());
    final alertsService = ProductService(
      repository: repo,
      sessionProvider: InMemorySessionProvider.cajero(),
    );
    final alerts = await alertsService.listLowStockAlerts(storeId);
    expect(alerts, isA<ApiSuccess<LowStockAlertsResponse>>());
    final item =
        (alerts as ApiSuccess<LowStockAlertsResponse>).data.items.single;
    expect(item.lowStockThreshold, 12);
    expect(item.stock, 4);
  });

  test('SC-194-API-01 create y search exponen marca', () async {
    final created = await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Yogurt batido',
        salePriceClp: 800,
        brand: 'Soprole',
      ),
    );
    expect(created, isA<ApiSuccess<ProductResponse>>());
    final data = (created as ApiSuccess<ProductResponse>).data;
    expect(data.brand, 'Soprole');
    final search = await service.searchProducts(storeId, 'soprole');
    expect(search, isA<ApiSuccess<SearchProductsResponse>>());
    final items = (search as ApiSuccess<SearchProductsResponse>).data.items;
    expect(items, hasLength(1));
    expect(items.first.brand, 'Soprole');
  });

  test('SC-211-API ocultar producto y excluir de búsqueda', () async {
    final created = await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Item ocultable',
        salePriceClp: 700,
        initialStock: 3,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    final hidden = await service.setProductCatalogHidden(
      storeId,
      productId,
      const SetProductCatalogHiddenRequest(catalogHidden: true),
    );
    expect(hidden, isA<ApiSuccess<ProductResponse>>());
    expect(
      (hidden as ApiSuccess<ProductResponse>).data.catalogHidden,
      isTrue,
    );
    final search = await service.searchProducts(storeId, 'ocult');
    expect((search as ApiSuccess<SearchProductsResponse>).data.items, isEmpty);
    final listed = await service.listStoreProducts(storeId);
    final items = (listed as ApiSuccess<ListStoreProductsResponse>).data.items;
    expect(
      items.singleWhere((p) => p.id == productId).catalogHidden,
      isTrue,
    );
  });

  test('SC-216-API foto producto', () async {
    final created = await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Con imagen',
        salePriceClp: 800,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    final set = await service.setProductPhoto(
      storeId,
      productId,
      SetProductPhotoRequest(
        imageBytes: kTestPngBytes,
      ),
    );
    expect(set, isA<ApiSuccess<ProductResponse>>());
    expect(
      (set as ApiSuccess<ProductResponse>).data.photoLocalPath,
      isNotNull,
    );
    final bytes = await service.getProductPhotoBytes(storeId, productId);
    expect(bytes, isA<ApiSuccess<ProductPhotoBytesResponse>>());
    expect(
      (bytes as ApiSuccess<ProductPhotoBytesResponse>).data.bytes,
      kTestPngBytes,
    );
    final search = await service.searchProducts(storeId, 'Con imagen');
    final hit = (search as ApiSuccess<SearchProductsResponse>)
        .data
        .items
        .single;
    expect(hit.photoLocalPath, isNotNull);
  });

  test('SC-218-API peso y dimensiones en producto', () async {
    final created = await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Detergente',
        salePriceClp: 3500,
        weightGrams: 800,
        lengthCm: 15,
      ),
    );
    final productId = (created as ApiSuccess<ProductResponse>).data.id;
    expect(
      (created as ApiSuccess<ProductResponse>).data.weightGrams,
      800,
    );
    final updated = await service.setProductPhysicalSpecs(
      storeId,
      productId,
      const SetProductPhysicalSpecsRequest(
        weightGrams: 900,
        widthCm: 10,
      ),
    );
    expect(updated, isA<ApiSuccess<ProductResponse>>());
    final data = (updated as ApiSuccess<ProductResponse>).data;
    expect(data.weightGrams, 900);
    expect(data.widthCm, 10);
    expect(data.lengthCm, isNull);
  });

  test('searchProducts 200 con items', () async {
    await service.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Pan hallulla',
        salePriceClp: 500,
        initialStock: 20,
      ),
    );
    final result = await service.searchProducts(storeId, 'hall');
    expect(result, isA<ApiSuccess<SearchProductsResponse>>());
    final success = result as ApiSuccess<SearchProductsResponse>;
    expect(success.data.items, hasLength(1));
  });
}