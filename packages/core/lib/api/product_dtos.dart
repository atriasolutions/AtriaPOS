/// Request alineado a API-001 `POST .../products`.
class CreateProductRequest {
  const CreateProductRequest({
    required this.name,
    required this.salePriceClp,
    this.costClp,
    this.barcode,
    this.brand,
    this.initialStock = 0,
    this.blockWhenOutOfStock = true,
  });

  final String name;
  final int salePriceClp;
  final int? costClp;
  final String? barcode;
  final String? brand;
  final int initialStock;
  final bool blockWhenOutOfStock;
}

class ProductResponse {
  const ProductResponse({
    required this.id,
    required this.name,
    required this.salePriceClp,
    required this.stock,
    this.brand,
    this.qrPayload,
  });

  final String id;
  final String name;
  final int salePriceClp;
  final int stock;
  final String? brand;
  final String? qrPayload;
}

class ProductSearchItem {
  const ProductSearchItem({
    required this.id,
    required this.name,
    required this.salePriceClp,
    required this.stock,
    this.brand,
  });

  final String id;
  final String name;
  final int salePriceClp;
  final int stock;
  final String? brand;
}

class SearchProductsResponse {
  const SearchProductsResponse({required this.items});

  final List<ProductSearchItem> items;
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