import 'dart:async';

import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../di/pos_composition.dart';
import '../util/api_failure_handler.dart';
import '../widgets/product_photo_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.composition,
    required this.product,
  });

  final PosComposition composition;
  final ProductResponse product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  List<ProductReceiptHistoryItemResponse> _receipts = const [];
  bool _loading = true;
  String? _error;
  late bool _catalogHidden;
  bool _savingVisibility = false;
  bool _catalogChanged = false;
  String? _photoLocalPath;
  late final TextEditingController _costController;
  int? _costClp;
  bool _savingCost = false;

  @override
  void initState() {
    super.initState();
    _catalogHidden = widget.product.catalogHidden;
    _photoLocalPath = widget.product.photoLocalPath;
    _costClp = widget.product.costClp;
    _costController = TextEditingController(
      text: widget.product.costClp?.toString() ?? '',
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    _costController.dispose();
    super.dispose();
  }

  bool get _canSetCatalogVisibility {
    final role = widget.composition.sessionProvider.current?.role;
    if (role == null) return false;
    return AuthPolicy.allows(role, Permission.configurarCatalogo);
  }

  bool get _canEditCost => _canSetCatalogVisibility;

  Future<void> _saveCost() async {
    final costRaw = _costController.text.trim();
    final int? costClp;
    if (costRaw.isEmpty) {
      costClp = null;
    } else {
      final parsed = int.tryParse(costRaw);
      if (parsed == null || parsed < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('El costo debe ser un número ≥ 0.')),
        );
        return;
      }
      costClp = parsed;
    }
    if (costClp == _costClp) return;

    setState(() => _savingCost = true);
    final result = await widget.composition.productService.setProductCost(
      widget.composition.requireStoreId,
      widget.product.id,
      SetProductCostRequest(costClp: costClp),
    );
    if (!mounted) return;
    setState(() => _savingCost = false);

    switch (result) {
      case ApiSuccess<ProductResponse>(data: final data):
        setState(() => _costClp = data.costClp);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            key: Key('product_cost_saved_snackbar'),
            content: Text('Costo actualizado.'),
          ),
        );
      case ApiFailure<ProductResponse>(error: final e):
        if (handleApiFailure(context, widget.composition, e)) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.composition.inventoryService
        .listProductReceiptHistory(
      widget.composition.requireStoreId,
      widget.product.id,
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<ListProductReceiptHistoryResponse>(data: final data):
        setState(() {
          _receipts = data.items;
          _loading = false;
        });
      case ApiFailure<ListProductReceiptHistoryResponse>(error: final e):
        setState(() {
          _error = e.message;
          _loading = false;
        });
    }
  }

  Future<void> _onCatalogHiddenChanged(bool hidden) async {
    if (hidden && _catalogHidden == false) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Ocultar en Vender'),
          content: const Text(
            'El producto no aparecerá en la pantalla Vender. '
            'Las ventas anteriores y el stock se conservan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ocultar'),
            ),
          ],
        ),
      );
      if (confirm != true || !mounted) return;
    }

    setState(() => _savingVisibility = true);
    final result = await widget.composition.productService
        .setProductCatalogHidden(
      widget.composition.requireStoreId,
      widget.product.id,
      SetProductCatalogHiddenRequest(catalogHidden: hidden),
    );
    if (!mounted) return;
    setState(() => _savingVisibility = false);

    switch (result) {
      case ApiSuccess<ProductResponse>(data: final data):
        setState(() {
          _catalogHidden = data.catalogHidden;
          _catalogChanged = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: const Key('product_catalog_hidden_success'),
            content: Text(
              data.catalogHidden
                  ? 'Producto oculto en Vender.'
                  : 'Producto visible en Vender.',
            ),
          ),
        );
      case ApiFailure<ProductResponse>(error: final e):
        if (handleApiFailure(context, widget.composition, e)) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
    }
  }

  String _formatExpiry(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    return formatChileDateTime(parsed.toLocal()).split(' ').first;
  }

  String _formatReceived(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    return formatChileDateTime(parsed.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        leading: BackButton(
          onPressed: () => Navigator.of(context).pop(_catalogChanged),
        ),
      ),
      body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ProductPhotoSection(
              composition: widget.composition,
              productId: p.id,
              photoLocalPath: _photoLocalPath,
              onPhotoChanged: (path) => setState(() => _photoLocalPath = path),
            ),
            const SizedBox(height: 24),
            Text(
              'Stock actual: ${p.stock}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              'Precio venta: \$${p.salePriceClp}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (_canEditCost) ...[
              const SizedBox(height: 16),
              TextField(
                key: const Key('product_detail_cost_field'),
                controller: _costController,
                decoration: const InputDecoration(
                  labelText: 'Costo (CLP, opcional)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => _saveCost(),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('product_detail_cost_save_button'),
                onPressed: _savingCost ? null : _saveCost,
                child: const Text('Guardar costo'),
              ),
            ] else if (_costClp != null) ...[
              const SizedBox(height: 8),
              Text('Costo: \$$_costClp'),
            ],
            if (_catalogHidden) ...[
              const SizedBox(height: 8),
              Text(
                'Oculto en Vender',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (p.brand != null && p.brand!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Marca: ${p.brand}'),
            ],
            if (p.categoryName != null && p.categoryName!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Categoría: ${p.categoryName}'),
            ],
            if (_canSetCatalogVisibility) ...[
              const SizedBox(height: 16),
              SwitchListTile(
                key: const Key('product_catalog_hidden_switch'),
                title: const Text('Ocultar en Vender'),
                subtitle: const Text(
                  'No aparece en búsqueda de venta; sigue en stock y reportes.',
                ),
                value: _catalogHidden,
                onChanged:
                    _savingVisibility ? null : _onCatalogHiddenChanged,
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Últimas recepciones',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              Text(_error!)
            else if (_receipts.isEmpty)
              const Text(
                'Sin ingresos registrados con guía o lote.',
                key: Key('product_receipt_history_empty'),
              )
            else
              ..._receipts.map(
                (r) => Card(
                  key: Key('product_receipt_row_${r.movementId}'),
                  child: ListTile(
                    title: Text('+${r.quantity} unidades'),
                    subtitle: Text(
                      [
                        'Guía: ${r.guideRef ?? '—'}',
                        'Lote: ${r.lotRef ?? '—'}',
                        'Vence: ${_formatExpiry(r.lotExpiry)}',
                        'Ingreso: ${_formatReceived(r.receivedAt)}',
                      ].join(' · '),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}