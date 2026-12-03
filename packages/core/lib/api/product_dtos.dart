/// Request alineado a API-001 `POST .../products`.
class CreateProductRequest {
  const CreateProductRequest({
    required this.name,
    required this.salePriceClp,
    this.costClp,
    this.barcode,
    this.brand,
    this.categoryId,
    this.initialStock = 0,
    this.blockWhenOutOfStock = true,
    this.lowStockThreshold,
    this.weightGrams,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.generateProductQr = true,
    this.shortPlu,
  });

  final String name;
  final int salePriceClp;
  final int? costClp;
  final String? barcode;
  final String? brand;
  final String? categoryId;
  final int initialStock;
  final bool blockWhenOutOfStock;
  final int? lowStockThreshold;
  final int? weightGrams;
  final int? lengthCm;
  final int? widthCm;
  final int? heightCm;
  final bool generateProductQr;
  final String? shortPlu;
}

class SetProductPhysicalSpecsRequest {
  const SetProductPhysicalSpecsRequest({
    this.weightGrams,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
  });

  final int? weightGrams;
  final int? lengthCm;
  final int? widthCm;
  final int? heightCm;
}

class SetProductCatalogHiddenRequest {
  const SetProductCatalogHiddenRequest({required this.catalogHidden});

  final bool catalogHidden;
}

class SetProductCostRequest {
  const SetProductCostRequest({this.costClp});

  final int? costClp;
}

class SetProductPhotoRequest {
  const SetProductPhotoRequest({required this.imageBytes});

  final List<int> imageBytes;
}

class ProductPhotoBytesResponse {
  const ProductPhotoBytesResponse({
    required this.contentType,
    required this.bytes,
  });

  final String contentType;
  final List<int> bytes;
}

class ProductResponse {
  const ProductResponse({
    required this.id,
    required this.name,
    required this.salePriceClp,
    required this.stock,
    this.brand,
    this.categoryId,
    this.categoryName,
    this.qrPayload,
    this.catalogHidden = false,
    this.photoLocalPath,
    this.weightGrams,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.shortPlu,
    this.costClp,
    this.barcode,
  });

  final String id;
  final String name;
  final int salePriceClp;
  final int stock;
  final int? costClp;
  final String? brand;
  final String? categoryId;
  final String? categoryName;
  final String? shortPlu;
  final String? barcode;
  final String? qrPayload;
  final bool catalogHidden;
  final String? photoLocalPath;
  final int? weightGrams;
  final int? lengthCm;
  final int? widthCm;
  final int? heightCm;
}

class ProductSearchItem {
  const ProductSearchItem({
    required this.id,
    required this.name,
    required this.salePriceClp,
    required this.stock,
    this.brand,
    this.categoryId,
    this.categoryName,
    this.photoLocalPath,
    this.shortPlu,
  });

  final String id;
  final String name;
  final int salePriceClp;
  final int stock;
  final String? brand;
  final String? categoryId;
  final String? categoryName;
  final String? photoLocalPath;
  final String? shortPlu;
}

class SearchProductsResponse {
  const SearchProductsResponse({required this.items});

  final List<ProductSearchItem> items;
}

class CreateStoreProductCategoryRequest {
  const CreateStoreProductCategoryRequest({required this.name});

  final String name;
}

class StoreProductCategoryItemResponse {
  const StoreProductCategoryItemResponse({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class ListStoreProductCategoriesResponse {
  const ListStoreProductCategoriesResponse({required this.items});

  final List<StoreProductCategoryItemResponse> items;
}

class ListStoreProductsResponse {
  const ListStoreProductsResponse({required this.items});

  final List<ProductResponse> items;
}

/// RF-022 / API-014 — alerta operativa stock bajo (sin ranking).
class LowStockAlertItemResponse {
  const LowStockAlertItemResponse({
    required this.productId,
    required this.name,
    required this.stock,
    required this.lowStockThreshold,
    required this.salePriceClp,
  });

  final String productId;
  final String name;
  final int stock;
  final int lowStockThreshold;
  final int salePriceClp;
}

class LowStockAlertsResponse {
  const LowStockAlertsResponse({
    required this.asOf,
    required this.defaultLowStockThreshold,
    required this.alertCount,
    required this.items,
  });

  final String asOf;
  final int defaultLowStockThreshold;
  final int alertCount;
  final List<LowStockAlertItemResponse> items;
}

class RestockSuggestionItemResponse {
  const RestockSuggestionItemResponse({
    required this.productId,
    required this.name,
    required this.stock,
    required this.lowStockThreshold,
    required this.suggestedQty,
  });

  final String productId;
  final String name;
  final int stock;
  final int lowStockThreshold;
  final int suggestedQty;
}

class RestockSuggestionsResponse {
  const RestockSuggestionsResponse({
    required this.asOf,
    required this.defaultLowStockThreshold,
    required this.items,
  });

  final String asOf;
  final int defaultLowStockThreshold;
  final List<RestockSuggestionItemResponse> items;
}

class ProductMarginItemResponse {
  const ProductMarginItemResponse({
    required this.productId,
    required this.name,
    required this.salePriceClp,
    this.costClp,
    this.marginClp,
    this.marginPercent,
  });

  final String productId;
  final String name;
  final int salePriceClp;
  final int? costClp;
  final int? marginClp;
  final int? marginPercent;
}

class ProductMarginsResponse {
  const ProductMarginsResponse({
    required this.asOf,
    required this.withCostCount,
    required this.items,
  });

  final String asOf;
  final int withCostCount;
  final List<ProductMarginItemResponse> items;
}