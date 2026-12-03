import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';
import 'ports/store_product_category_repository.dart';
import 'ports/store_repository.dart';

class CreateProductInput {
  const CreateProductInput({
    required this.storeId,
    required this.name,
    required this.salePriceClp,
    this.initialStock = 0,
    this.barcode,
    this.brand,
    this.categoryId,
    this.costClp,
    this.blockWhenOutOfStock = true,
    this.lowStockThreshold,
    this.weightGrams,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.generateProductQr = true,
    this.shortPlu,
  });

  final StoreId storeId;
  final String name;
  final int salePriceClp;
  final int initialStock;
  final String? barcode;
  final String? brand;
  final String? categoryId;
  final int? costClp;
  final bool blockWhenOutOfStock;
  final int? lowStockThreshold;
  final int? weightGrams;
  final int? lengthCm;
  final int? widthCm;
  final int? heightCm;
  final bool generateProductQr;
  final String? shortPlu;
}

class CreateProduct {
  CreateProduct(
    this._repository,
    this._sessions, [
    StoreRepository? stores,
    StoreProductCategoryRepository? categories,
  ])  : _stores = stores,
        _categories = categories;

  final ProductRepository _repository;
  final SessionProvider _sessions;
  final StoreRepository? _stores;
  final StoreProductCategoryRepository? _categories;

  Future<Product> call(CreateProductInput input) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.configurarCatalogo,
    );
    await _enforceBarcodePolicy(input);
    await _validateCategory(input);
    if (input.barcode != null && input.barcode!.trim().isNotEmpty) {
      final existing = await _repository.findByBarcode(
        input.storeId,
        input.barcode!.trim(),
      );
      if (existing != null) {
        throw ConflictFailure(
          'Ya existe un producto con ese código de barras',
          details: {'barcode': input.barcode!.trim()},
        );
      }
    }

    String? normalizedShortPlu;
    if (input.shortPlu != null && input.shortPlu!.trim().isNotEmpty) {
      normalizedShortPlu = ProductShortPlu.normalize(input.shortPlu);
      ProductShortPlu.validateFormat(normalizedShortPlu!);
      final pluExists = await _repository.findByShortPlu(
        input.storeId,
        normalizedShortPlu,
      );
      if (pluExists != null) {
        throw ConflictFailure(
          'Ya existe un producto con ese PLU en esta tienda',
          details: {'shortPlu': normalizedShortPlu},
        );
      }
    }

    final product = Product.create(
      id: newProductId(),
      storeId: input.storeId,
      name: input.name,
      salePriceClp: input.salePriceClp,
      initialStock: input.initialStock,
      barcode: input.barcode,
      brand: input.brand,
      categoryId: input.categoryId,
      costClp: input.costClp,
      blockWhenOutOfStock: input.blockWhenOutOfStock,
      lowStockThreshold: input.lowStockThreshold,
      weightGrams: input.weightGrams,
      lengthCm: input.lengthCm,
      widthCm: input.widthCm,
      heightCm: input.heightCm,
      generateProductQr: input.generateProductQr,
      shortPlu: normalizedShortPlu,
    );

    await _repository.save(product);
    return product;
  }

  Future<void> _validateCategory(CreateProductInput input) async {
    final categories = _categories;
    final id = input.categoryId?.trim();
    if (id == null || id.isEmpty) return;
    if (categories == null) return;
    final cat = await categories.findById(input.storeId, id);
    if (cat == null) {
      throw const ValidationFailure('La categoría indicada no existe en esta tienda');
    }
  }

  Future<void> _enforceBarcodePolicy(CreateProductInput input) async {
    final stores = _stores;
    if (stores == null) return;
    final store = await stores.findById(input.storeId);
    if (store == null) return;
    final template = StoreOperationalConfigResolver.effectiveTemplate(store);
    if (!template.hasFeature(PosFeature.barcodeRequiredCatalog)) return;
    final barcode = input.barcode?.trim() ?? '';
    if (barcode.isEmpty) {
      throw const ValidationFailure(
        'El código de barras es obligatorio en esta tienda',
      );
    }
  }
}