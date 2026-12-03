import 'failures.dart';
import 'product_physical_specs.dart';
import 'product_id.dart';
import 'product_qr.dart';
import 'store_id.dart';

/// Producto de catálogo (DEC-007 IVA incluido, DEC-008 enteros CLP, DEC-009 sin pesables).
class Product {
  Product({
    required this.id,
    required this.storeId,
    required this.name,
    required this.salePriceClp,
    required this.stock,
    this.barcode,
    this.brand,
    this.categoryId,
    this.shortPlu,
    this.qrPayload,
    this.costClp,
    this.blockWhenOutOfStock = true,
    this.lowStockThreshold,
    this.catalogHidden = false,
    this.photoLocalPath,
    this.weightGrams,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
  });

  final ProductId id;
  final StoreId storeId;
  final String name;
  final int salePriceClp;
  final int? costClp;
  final String? barcode;
  final String? brand;
  final String? categoryId;
  final String? shortPlu;
  final String? qrPayload;
  final int stock;
  final bool blockWhenOutOfStock;
  final int? lowStockThreshold;
  final bool catalogHidden;
  final String? photoLocalPath;
  final int? weightGrams;
  final int? lengthCm;
  final int? widthCm;
  final int? heightCm;

  static Product create({
    required ProductId id,
    required StoreId storeId,
    required String name,
    required int salePriceClp,
    required int initialStock,
    String? barcode,
    String? brand,
    String? categoryId,
    String? shortPlu,
    int? costClp,
    bool blockWhenOutOfStock = true,
    int? lowStockThreshold,
    int? weightGrams,
    int? lengthCm,
    int? widthCm,
    int? heightCm,
    bool generateProductQr = true,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationFailure('El nombre del producto es obligatorio');
    }
    if (salePriceClp <= 0) {
      throw const ValidationFailure('El precio de venta debe ser mayor a 0');
    }
    if (initialStock < 0) {
      throw const ValidationFailure('El stock inicial no puede ser negativo');
    }
    if (costClp != null && costClp < 0) {
      throw const ValidationFailure('El costo no puede ser negativo');
    }
    if (lowStockThreshold != null && lowStockThreshold < 0) {
      throw const ValidationFailure(
        'El umbral de stock bajo no puede ser negativo',
      );
    }
    ProductPhysicalSpecs.validate(
      weightGrams: weightGrams,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );

    return Product(
      id: id,
      storeId: storeId,
      name: trimmedName,
      salePriceClp: salePriceClp,
      stock: initialStock,
      barcode: barcode?.trim().isEmpty == true ? null : barcode?.trim(),
      brand: brand?.trim().isEmpty == true ? null : brand?.trim(),
      categoryId: categoryId?.trim().isEmpty == true ? null : categoryId?.trim(),
      shortPlu: shortPlu,
      qrPayload:
          generateProductQr ? buildProductQrPayload(storeId, id) : null,
      costClp: costClp,
      blockWhenOutOfStock: blockWhenOutOfStock,
      lowStockThreshold: lowStockThreshold,
      catalogHidden: false,
      weightGrams: weightGrams,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );
  }

  Product withCost(int? costClp) {
    if (costClp != null && costClp < 0) {
      throw const ValidationFailure('El costo no puede ser negativo');
    }
    return Product(
      id: id,
      storeId: storeId,
      name: name,
      salePriceClp: salePriceClp,
      stock: stock,
      barcode: barcode,
      brand: brand,
      categoryId: categoryId,
      shortPlu: shortPlu,
      qrPayload: qrPayload,
      costClp: costClp,
      blockWhenOutOfStock: blockWhenOutOfStock,
      lowStockThreshold: lowStockThreshold,
      catalogHidden: catalogHidden,
      photoLocalPath: photoLocalPath,
      weightGrams: weightGrams,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );
  }

  Product withPhysicalSpecs({
    int? weightGrams,
    int? lengthCm,
    int? widthCm,
    int? heightCm,
  }) {
    ProductPhysicalSpecs.validate(
      weightGrams: weightGrams,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );
    return Product(
      id: id,
      storeId: storeId,
      name: name,
      salePriceClp: salePriceClp,
      stock: stock,
      barcode: barcode,
      brand: brand,
      categoryId: categoryId,
      shortPlu: shortPlu,
      qrPayload: qrPayload,
      costClp: costClp,
      blockWhenOutOfStock: blockWhenOutOfStock,
      lowStockThreshold: lowStockThreshold,
      catalogHidden: catalogHidden,
      photoLocalPath: photoLocalPath,
      weightGrams: weightGrams,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );
  }

  /// Visibilidad en Vender (RF-106, DEC-035).
  Product withCatalogHidden(bool hidden) {
    return Product(
      id: id,
      storeId: storeId,
      name: name,
      salePriceClp: salePriceClp,
      stock: stock,
      barcode: barcode,
      brand: brand,
      categoryId: categoryId,
      shortPlu: shortPlu,
      qrPayload: qrPayload,
      costClp: costClp,
      blockWhenOutOfStock: blockWhenOutOfStock,
      lowStockThreshold: lowStockThreshold,
      catalogHidden: hidden,
      photoLocalPath: photoLocalPath,
      weightGrams: weightGrams,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );
  }

  Product withPhotoLocalPath(String? path) {
    return Product(
      id: id,
      storeId: storeId,
      name: name,
      salePriceClp: salePriceClp,
      stock: stock,
      barcode: barcode,
      brand: brand,
      categoryId: categoryId,
      shortPlu: shortPlu,
      qrPayload: qrPayload,
      costClp: costClp,
      blockWhenOutOfStock: blockWhenOutOfStock,
      lowStockThreshold: lowStockThreshold,
      catalogHidden: catalogHidden,
      photoLocalPath: path,
      weightGrams: weightGrams,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );
  }

  /// Stock actualizado; rechaza cantidad negativa (RF-021).
  Product withStock(int newStock) {
    if (newStock < 0) {
      throw const ValidationFailure(
        'El stock no puede quedar negativo',
      );
    }
    return Product(
      id: id,
      storeId: storeId,
      name: name,
      salePriceClp: salePriceClp,
      stock: newStock,
      barcode: barcode,
      brand: brand,
      categoryId: categoryId,
      shortPlu: shortPlu,
      qrPayload: qrPayload,
      costClp: costClp,
      blockWhenOutOfStock: blockWhenOutOfStock,
      lowStockThreshold: lowStockThreshold,
      catalogHidden: catalogHidden,
      photoLocalPath: photoLocalPath,
      weightGrams: weightGrams,
      lengthCm: lengthCm,
      widthCm: widthCm,
      heightCm: heightCm,
    );
  }

  Product applyStockDelta(int delta) => withStock(stock + delta);
}