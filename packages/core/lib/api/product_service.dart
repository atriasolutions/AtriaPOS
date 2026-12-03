import '../application/application.dart';
import '../domain/domain.dart';
import 'api_error.dart';
import 'api_result.dart';
import 'product_dtos.dart';

class ProductService {
  factory ProductService({
    ProductRepository? repository,
    SessionProvider? sessionProvider,
    StoreRepository? storeRepository,
    StoreProductCategoryRepository? categoryRepository,
    ProductPhotoStorage? photoStorage,
  }) {
    final repo = repository ?? InMemoryProductRepository();
    final categories =
        categoryRepository ?? InMemoryStoreProductCategoryRepository();
    final sessions =
        sessionProvider ?? InMemorySessionProvider.supervisor();
    final photos = photoStorage ?? InMemoryProductPhotoStorage();
    return ProductService._(
      repo,
      categories,
      sessions,
      storeRepository,
      photos,
    );
  }

  ProductService._(
    ProductRepository repository,
    StoreProductCategoryRepository categories,
    SessionProvider sessions,
    StoreRepository? storeRepository,
    ProductPhotoStorage photoStorage,
  )   : _repository = repository,
        _categories = categories,
        _sessions = sessions,
        _create = CreateProduct(
          repository,
          sessions,
          storeRepository,
          categories,
        ),
        _search = SearchProducts(repository),
        _list = ListStoreProducts(repository, sessions),
        _listLowStockAlerts = ListLowStockAlerts(repository, sessions),
        _listRestockSuggestions =
            ListRestockSuggestions(repository, sessions),
        _listCategories = ListStoreProductCategories(categories, sessions),
        _createCategory = CreateStoreProductCategory(categories, sessions),
        _setCatalogHidden = SetProductCatalogHidden(repository, sessions),
        _photoStorage = photoStorage,
        _setPhoto = SetProductPhoto(repository, photoStorage, sessions),
        _clearPhoto = ClearProductPhoto(repository, photoStorage, sessions),
        _getPhotoBytes = GetProductPhotoBytes(repository, photoStorage),
        _setPhysicalSpecs =
            SetProductPhysicalSpecs(repository, sessions),
        _setCost = SetProductCost(repository, sessions),
        _listProductMargins = ListProductMargins(repository, sessions);

  final ProductRepository _repository;
  final StoreProductCategoryRepository _categories;
  final SessionProvider _sessions;
  final CreateProduct _create;
  final SearchProducts _search;
  final ListStoreProducts _list;
  final ListLowStockAlerts _listLowStockAlerts;
  final ListRestockSuggestions _listRestockSuggestions;
  final ListStoreProductCategories _listCategories;
  final CreateStoreProductCategory _createCategory;
  final SetProductCatalogHidden _setCatalogHidden;
  final ProductPhotoStorage _photoStorage;
  final SetProductPhoto _setPhoto;
  final ClearProductPhoto _clearPhoto;
  final GetProductPhotoBytes _getPhotoBytes;
  final SetProductPhysicalSpecs _setPhysicalSpecs;
  final SetProductCost _setCost;
  final ListProductMargins _listProductMargins;

  ProductPhotoStorage get photoStorage => _photoStorage;

  bool _sessionCanViewCost() {
    final role = _sessions.current?.role;
    if (role == null) return false;
    return AuthPolicy.allows(role, Permission.consultarReportes);
  }

  Future<ApiResult<ProductResponse>> createProduct(
    StoreId storeId,
    CreateProductRequest request,
  ) async {
    try {
      final product = await _create(
        CreateProductInput(
          storeId: storeId,
          name: request.name,
          salePriceClp: request.salePriceClp,
          initialStock: request.initialStock,
          barcode: request.barcode,
          brand: request.brand,
          categoryId: request.categoryId,
          costClp: request.costClp,
          blockWhenOutOfStock: request.blockWhenOutOfStock,
          lowStockThreshold: request.lowStockThreshold,
          weightGrams: request.weightGrams,
          lengthCm: request.lengthCm,
          widthCm: request.widthCm,
          heightCm: request.heightCm,
          generateProductQr: request.generateProductQr,
          shortPlu: request.shortPlu,
        ),
      );
      final names = await _categoryNameMap(storeId);
      return ApiSuccess(
        _toResponse(product, names, includeCost: _sessionCanViewCost()),
        statusCode: 201,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on ConflictFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 409,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<SearchProductsResponse>> searchProducts(
    StoreId storeId,
    String query, {
    String? categoryId,
    bool includeCatalogHidden = false,
  }) async {
    final products = await _search(
      storeId,
      query,
      categoryId: categoryId,
      excludeCatalogHidden: !includeCatalogHidden,
    );
    final names = await _categoryNameMap(storeId);
    final items = products.map((p) => _toSearchItem(p, names)).toList();
    return ApiSuccess(SearchProductsResponse(items: items), statusCode: 200);
  }

  Future<ApiResult<ListStoreProductCategoriesResponse>>
      listStoreProductCategories(StoreId storeId) async {
    try {
      final items = await _listCategories(storeId);
      return ApiSuccess(
        ListStoreProductCategoriesResponse(
          items: items
              .map(
                (c) => StoreProductCategoryItemResponse(
                  id: c.id,
                  name: c.name,
                ),
              )
              .toList(),
        ),
        statusCode: 200,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<StoreProductCategoryItemResponse>> createStoreProductCategory(
    StoreId storeId,
    CreateStoreProductCategoryRequest request,
  ) async {
    try {
      final created = await _createCategory(
        CreateStoreProductCategoryInput(
          storeId: storeId,
          name: request.name,
        ),
      );
      return ApiSuccess(
        StoreProductCategoryItemResponse(id: created.id, name: created.name),
        statusCode: 201,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<LowStockAlertsResponse>> listLowStockAlerts(
    StoreId storeId,
  ) async {
    try {
      final snapshot = await _listLowStockAlerts(storeId);
      return ApiSuccess(
        LowStockAlertsResponse(
          asOf: snapshot.asOfUtc.toIso8601String(),
          defaultLowStockThreshold: snapshot.defaultLowStockThreshold,
          alertCount: snapshot.alertCount,
          items: snapshot.items
              .map(
                (i) => LowStockAlertItemResponse(
                  productId: i.productId,
                  name: i.name,
                  stock: i.stock,
                  lowStockThreshold: i.lowStockThreshold,
                  salePriceClp: i.salePriceClp,
                ),
              )
              .toList(),
        ),
        statusCode: 200,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ProductMarginsResponse>> listProductMargins(
    StoreId storeId,
  ) async {
    try {
      final snapshot = await _listProductMargins(storeId);
      return ApiSuccess(
        ProductMarginsResponse(
          asOf: snapshot.asOfUtc.toIso8601String(),
          withCostCount: snapshot.withCostCount,
          items: [
            for (final i in snapshot.items)
              ProductMarginItemResponse(
                productId: i.productId,
                name: i.name,
                salePriceClp: i.salePriceClp,
                costClp: i.costClp,
                marginClp: i.marginClp,
                marginPercent: i.marginPercent,
              ),
          ],
        ),
        statusCode: 200,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<RestockSuggestionsResponse>> listRestockSuggestions(
    StoreId storeId,
  ) async {
    try {
      final snapshot = await _listRestockSuggestions(storeId);
      return ApiSuccess(
        RestockSuggestionsResponse(
          asOf: snapshot.asOfUtc.toIso8601String(),
          defaultLowStockThreshold: snapshot.defaultLowStockThreshold,
          items: [
            for (final i in snapshot.items)
              RestockSuggestionItemResponse(
                productId: i.productId,
                name: i.name,
                stock: i.stock,
                lowStockThreshold: i.lowStockThreshold,
                suggestedQty: i.suggestedQty,
              ),
          ],
        ),
        statusCode: 200,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ProductResponse>> setProductPhoto(
    StoreId storeId,
    ProductId productId,
    SetProductPhotoRequest request,
  ) async {
    try {
      final product = await _setPhoto(
        SetProductPhotoInput(
          storeId: storeId,
          productId: productId,
          imageBytes: request.imageBytes,
        ),
      );
      final names = await _categoryNameMap(storeId);
      return ApiSuccess(
        _toResponse(product, names, includeCost: _sessionCanViewCost()),
        statusCode: 200,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ProductResponse>> clearProductPhoto(
    StoreId storeId,
    ProductId productId,
  ) async {
    try {
      final product = await _clearPhoto(
        ClearProductPhotoInput(storeId: storeId, productId: productId),
      );
      final names = await _categoryNameMap(storeId);
      return ApiSuccess(
        _toResponse(product, names, includeCost: _sessionCanViewCost()),
        statusCode: 200,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ProductPhotoBytesResponse>> getProductPhotoBytes(
    StoreId storeId,
    ProductId productId,
  ) async {
    try {
      final bytes = await _getPhotoBytes(storeId, productId);
      final contentType = _inferContentType(bytes);
      return ApiSuccess(
        ProductPhotoBytesResponse(contentType: contentType, bytes: bytes),
        statusCode: 200,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    }
  }

  String _inferContentType(List<int> bytes) {
    try {
      final ext = ProductPhotoPolicy.validateAndInferExtension(bytes);
      return ext == 'png' ? 'image/png' : 'image/jpeg';
    } catch (_) {
      return 'application/octet-stream';
    }
  }

  Future<ApiResult<ProductResponse>> setProductCost(
    StoreId storeId,
    ProductId productId,
    SetProductCostRequest request,
  ) async {
    try {
      final product = await _setCost(
        SetProductCostInput(
          storeId: storeId,
          productId: productId,
          costClp: request.costClp,
        ),
      );
      final names = await _categoryNameMap(storeId);
      return ApiSuccess(
        _toResponse(product, names, includeCost: true),
        statusCode: 200,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ProductResponse>> setProductPhysicalSpecs(
    StoreId storeId,
    ProductId productId,
    SetProductPhysicalSpecsRequest request,
  ) async {
    try {
      final product = await _setPhysicalSpecs(
        SetProductPhysicalSpecsInput(
          storeId: storeId,
          productId: productId,
          weightGrams: request.weightGrams,
          lengthCm: request.lengthCm,
          widthCm: request.widthCm,
          heightCm: request.heightCm,
        ),
      );
      final names = await _categoryNameMap(storeId);
      return ApiSuccess(
        _toResponse(product, names, includeCost: _sessionCanViewCost()),
        statusCode: 200,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ProductResponse>> setProductCatalogHidden(
    StoreId storeId,
    ProductId productId,
    SetProductCatalogHiddenRequest request,
  ) async {
    try {
      final product = await _setCatalogHidden(
        SetProductCatalogHiddenInput(
          storeId: storeId,
          productId: productId,
          catalogHidden: request.catalogHidden,
        ),
      );
      final names = await _categoryNameMap(storeId);
      return ApiSuccess(
        _toResponse(product, names, includeCost: _sessionCanViewCost()),
        statusCode: 200,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ListStoreProductsResponse>> listStoreProducts(
    StoreId storeId,
  ) async {
    try {
      final products = await _list(storeId);
      final names = await _categoryNameMap(storeId);
      final includeCost = _sessionCanViewCost();
      final items =
          products.map((p) => _toResponse(p, names, includeCost: includeCost)).toList();
      return ApiSuccess(
        ListStoreProductsResponse(items: items),
        statusCode: 200,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<Map<String, String>> _categoryNameMap(StoreId storeId) async {
    try {
      final cats = await _categories.listByStore(storeId);
      return {for (final c in cats) c.id: c.name};
    } catch (_) {
      return {};
    }
  }

  ProductResponse _toResponse(
    Product product,
    Map<String, String> categoryNames, {
    bool includeCost = false,
  }) =>
      ProductResponse(
        id: product.id,
        name: product.name,
        salePriceClp: product.salePriceClp,
        stock: product.stock,
        costClp: includeCost ? product.costClp : null,
        brand: product.brand,
        categoryId: product.categoryId,
        categoryName: product.categoryId == null
            ? null
            : categoryNames[product.categoryId!],
        shortPlu: product.shortPlu,
        barcode: product.barcode,
        qrPayload: product.qrPayload,
        catalogHidden: product.catalogHidden,
        photoLocalPath: product.photoLocalPath,
        weightGrams: product.weightGrams,
        lengthCm: product.lengthCm,
        widthCm: product.widthCm,
        heightCm: product.heightCm,
      );

  ProductSearchItem _toSearchItem(
    Product product,
    Map<String, String> categoryNames,
  ) =>
      ProductSearchItem(
        id: product.id,
        name: product.name,
        salePriceClp: product.salePriceClp,
        stock: product.stock,
        brand: product.brand,
        categoryId: product.categoryId,
        categoryName: product.categoryId == null
            ? null
            : categoryNames[product.categoryId!],
        photoLocalPath: product.photoLocalPath,
        shortPlu: product.shortPlu,
      );

  /// Expuesto para tests de integración con repositorio compartido.
  ProductRepository get repository => _repository;

  StoreProductCategoryRepository get categoryRepository => _categories;
}