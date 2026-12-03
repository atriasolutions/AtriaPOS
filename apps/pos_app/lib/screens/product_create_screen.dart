import 'dart:async';

import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../di/pos_composition.dart';
import '../widgets/product_photo_widgets.dart';

class ProductCreateScreen extends StatefulWidget {
  const ProductCreateScreen({
    super.key,
    required this.composition,
    this.initialBarcode,
  });

  final PosComposition composition;
  final String? initialBarcode;

  @override
  State<ProductCreateScreen> createState() => _ProductCreateScreenState();
}

class _ProductCreateScreenState extends State<ProductCreateScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController(text: '0');
  final _barcodeController = TextEditingController();
  final _brandController = TextEditingController();
  final _shortPluController = TextEditingController();
  final _costController = TextEditingController();
  final _lowStockThresholdController = TextEditingController();
  bool _submitting = false;
  bool _generateProductQr = true;
  bool _barcodeRequired = false;
  bool _catalogPolicyLoaded = false;
  String? _createdQrPayload;
  ProductResponse? _createdProduct;
  String? _selectedCategoryId;
  List<StoreProductCategoryItemResponse> _categories = const [];
  StreamSubscription<String>? _scanSub;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialBarcode?.trim();
    if (initial != null && initial.isNotEmpty) {
      _barcodeController.text = initial;
    }
    unawaited(_loadCatalogPolicy());
    unawaited(_loadCategories());
    unawaited(widget.composition.scannerIngress.start());
    _scanSub ??=
        widget.composition.scannerIngress.scans.listen(_onProductScan);
  }

  Future<void> _loadCategories() async {
    final result = await widget.composition.productService
        .listStoreProductCategories(widget.composition.requireStoreId);
    if (!mounted) return;
    if (result case ApiSuccess<ListStoreProductCategoriesResponse>(data: final data)) {
      setState(() => _categories = data.items);
    }
  }

  Future<void> _loadCatalogPolicy() async {
    final store = await widget.composition.resolveActiveStore();
    if (store == null || !mounted) return;
    final tpl = widget.composition.effectiveTemplateForStore(store);
    final required = tpl.hasFeature(PosFeature.barcodeRequiredCatalog);
    setState(() {
      _barcodeRequired = required;
      _catalogPolicyLoaded = true;
    });
  }

  void _onProductScan(String raw) {
    if (!widget.composition.scanDedupGate.shouldProcess(raw)) return;
    final code = raw.trim();
    if (code.isEmpty || code.startsWith('atria:product:')) return;
    if (!mounted) return;
    setState(() => _barcodeController.text = code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: const Key('product_create_scan_snackbar'),
        content: Text('Código leído: $code'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _barcodeController.dispose();
    _brandController.dispose();
    _shortPluController.dispose();
    _costController.dispose();
    _lowStockThresholdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _snack('Ingrese el nombre del producto.');
      return;
    }
    final price = int.tryParse(_priceController.text.trim());
    if (price == null || price <= 0) {
      _snack('Ingrese un precio de venta mayor a cero.');
      return;
    }
    final stock = int.tryParse(_stockController.text.trim()) ?? 0;
    if (stock < 0) {
      _snack('El stock inicial no puede ser negativo.');
      return;
    }
    final barcodeRaw = _barcodeController.text.trim();
    final barcode = barcodeRaw.isEmpty ? null : barcodeRaw;
    final brandRaw = _brandController.text.trim();
    final brand = brandRaw.isEmpty ? null : brandRaw;
    final shortPluRaw = _shortPluController.text.trim();
    final shortPlu = shortPluRaw.isEmpty ? null : shortPluRaw;
    final costRaw = _costController.text.trim();
    final int? costClp;
    if (costRaw.isEmpty) {
      costClp = null;
    } else {
      final parsedCost = int.tryParse(costRaw);
      if (parsedCost == null || parsedCost < 0) {
        _snack('El costo debe ser un número entero ≥ 0.');
        return;
      }
      costClp = parsedCost;
    }
    if (_barcodeRequired && barcode == null) {
      _snack('El código de barras es obligatorio en esta tienda.');
      return;
    }
    final thresholdRaw = _lowStockThresholdController.text.trim();
    final int? lowStockThreshold;
    if (thresholdRaw.isEmpty) {
      lowStockThreshold = null;
    } else {
      final parsed = int.tryParse(thresholdRaw);
      if (parsed == null || parsed < 0) {
        _snack('El umbral de stock bajo debe ser un número entero ≥ 0.');
        return;
      }
      lowStockThreshold = parsed;
    }

    setState(() => _submitting = true);
    final result = await widget.composition.productService.createProduct(
      widget.composition.requireStoreId,
      CreateProductRequest(
        name: name,
        salePriceClp: price,
        initialStock: stock,
        barcode: barcode,
        brand: brand,
        categoryId: _selectedCategoryId,
        lowStockThreshold: lowStockThreshold,
        generateProductQr: _generateProductQr,
        shortPlu: shortPlu,
        costClp: costClp,
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    switch (result) {
      case ApiSuccess<ProductResponse>(data: final data):
        setState(() {
          _createdQrPayload = data.qrPayload;
          _createdProduct = data;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: const Key('product_create_success_snackbar'),
            content: Text('Producto creado: ${data.name} (stock ${data.stock}).'),
          ),
        );
        if (Navigator.of(context).canPop() && data.qrPayload == null) {
          Navigator.of(context).pop(true);
        } else if (!Navigator.of(context).canPop()) {
          _nameController.clear();
          _priceController.clear();
          _stockController.text = '0';
          _barcodeController.clear();
          _brandController.clear();
          _shortPluController.clear();
          _costController.clear();
          _lowStockThresholdController.clear();
          _selectedCategoryId = null;
        }
      case ApiFailure<ProductResponse>(error: final e):
        _snack(e.message);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildBarcodeField() {
    final label = _barcodeRequired
        ? 'Código de barras (obligatorio)'
        : 'Código de barras (opcional)';
    return TextField(
      key: const Key('product_create_barcode_field'),
      controller: _barcodeController,
      autofocus: _barcodeRequired &&
          _barcodeController.text.trim().isEmpty &&
          _catalogPolicyLoaded,
      decoration: InputDecoration(
        labelText: label,
        hintText:
            _barcodeRequired ? 'Escanee o escriba el código de la etiqueta' : null,
        border: const OutlineInputBorder(),
      ),
      textInputAction: TextInputAction.done,
      onSubmitted: (_) {
        final code = _barcodeController.text.trim();
        if (code.isEmpty) return;
        if (!widget.composition.scanDedupGate.shouldProcess(code)) return;
        setState(() => _barcodeController.text = code);
      },
    );
  }

  Widget _buildNameField() {
    return TextField(
      key: const Key('product_create_name_field'),
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'Nombre',
        helperText: 'Como aparece en el ticket y en la búsqueda',
        border: OutlineInputBorder(),
      ),
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _buildCategoryField() {
    return DropdownButtonFormField<String?>(
      key: const Key('product_create_category_field'),
      value: _selectedCategoryId,
      decoration: const InputDecoration(
        labelText: 'Categoría (opcional)',
        border: OutlineInputBorder(),
      ),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('Sin categoría'),
        ),
        ..._categories.map(
          (c) => DropdownMenuItem<String?>(
            value: c.id,
            child: Text(c.name),
          ),
        ),
      ],
      onChanged: (v) => setState(() => _selectedCategoryId = v),
    );
  }

  Widget _buildShortPluField() {
    return TextField(
      key: const Key('product_create_short_plu_field'),
      controller: _shortPluController,
      decoration: const InputDecoration(
        labelText: 'PLU interno (opcional)',
        helperText: 'Código corto para buscar en Vender (máx. 16 caracteres)',
        border: OutlineInputBorder(),
      ),
      textCapitalization: TextCapitalization.characters,
      maxLength: 16,
    );
  }

  Widget _buildBrandField() {
    return TextField(
      key: const Key('product_create_brand_field'),
      controller: _brandController,
      decoration: const InputDecoration(
        labelText: 'Marca (opcional)',
        helperText: 'Permite buscar por marca en Vender',
        border: OutlineInputBorder(),
      ),
      textCapitalization: TextCapitalization.words,
    );
  }

  Widget _buildPriceField() {
    return TextField(
      key: const Key('product_create_price_field'),
      controller: _priceController,
      decoration: const InputDecoration(
        labelText: 'Precio venta (CLP, IVA incluido)',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  Widget _buildCostField() {
    return TextField(
      key: const Key('product_create_cost_field'),
      controller: _costController,
      decoration: const InputDecoration(
        labelText: 'Costo (CLP, opcional)',
        helperText: 'Solo supervisor. Habilita margen en reportes.',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  Widget _buildStockField() {
    return TextField(
      key: const Key('product_create_stock_field'),
      controller: _stockController,
      decoration: const InputDecoration(
        labelText: 'Stock inicial',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  Widget _buildGenerateQrCheckbox() {
    return CheckboxListTile(
      key: const Key('product_create_generate_qr_checkbox'),
      value: _generateProductQr,
      onChanged: _submitting
          ? null
          : (value) => setState(() => _generateProductQr = value ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      title: const Text('Generar código QR del producto'),
      subtitle: const Text(
        'Opcional. Sirve para escanear en Vender o companion sin código de barras.',
      ),
    );
  }

  Widget _buildLowStockThresholdField() {
    return TextField(
      key: const Key('product_create_low_stock_threshold_field'),
      controller: _lowStockThresholdController,
      decoration: const InputDecoration(
        labelText: 'Umbral stock bajo (opcional)',
        helperText: 'Vacío = por defecto 5 unidades para alertas de stock bajo',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    );
  }

  Widget? _buildBarrioBanner(BuildContext context) {
    if (!_barcodeRequired) return null;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: const Key('product_create_barcode_banner'),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.qr_code_scanner_outlined, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Perfil almacén de barrio: el código de barras va primero. '
                'Use el escáner o escríbalo antes del nombre.',
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _formFields() {
    final gap = const SizedBox(height: 12);
    if (_barcodeRequired) {
      return [
        _buildBarcodeField(),
        gap,
        _buildNameField(),
        gap,
        _buildBrandField(),
        gap,
        _buildShortPluField(),
        gap,
        _buildCategoryField(),
        gap,
        _buildPriceField(),
        gap,
        _buildCostField(),
        gap,
        _buildStockField(),
        gap,
        _buildLowStockThresholdField(),
        gap,
        _buildGenerateQrCheckbox(),
      ];
    }
    return [
      _buildNameField(),
      gap,
      _buildBrandField(),
      gap,
      _buildShortPluField(),
      gap,
      _buildCategoryField(),
      gap,
      _buildPriceField(),
      gap,
      _buildCostField(),
      gap,
      _buildStockField(),
      gap,
      _buildLowStockThresholdField(),
      gap,
      _buildBarcodeField(),
      gap,
      _buildGenerateQrCheckbox(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final banner = _buildBarrioBanner(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo producto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (banner != null) ...[
              banner,
              const SizedBox(height: 12),
            ],
            ..._formFields(),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('product_create_submit_button'),
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar producto'),
            ),
            if (_createdProduct case final created?) ...[
              const SizedBox(height: 24),
              ProductPhotoSection(
                key: const Key('product_create_photo_section'),
                composition: widget.composition,
                productId: created.id,
                photoLocalPath: created.photoLocalPath,
                onPhotoChanged: (path) {
                  setState(
                    () => _createdProduct = ProductResponse(
                      id: created.id,
                      name: created.name,
                      salePriceClp: created.salePriceClp,
                      stock: created.stock,
                      brand: created.brand,
                      categoryId: created.categoryId,
                      categoryName: created.categoryName,
                      barcode: created.barcode,
                      qrPayload: created.qrPayload,
                      catalogHidden: created.catalogHidden,
                      photoLocalPath: path,
                    ),
                  );
                },
              ),
            ],
            if (_createdQrPayload case final payload?) ...[
              const SizedBox(height: 24),
              const Text('Código QR del producto'),
              const SizedBox(height: 8),
              Center(
                child: QrImageView(
                  key: const Key('product_qr_image'),
                  data: payload,
                  size: 180,
                ),
              ),
              const SizedBox(height: 8),
              SelectableText(payload),
            ],
            if (_createdProduct != null && Navigator.of(context).canPop()) ...[
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('product_create_done_button'),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Listo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}