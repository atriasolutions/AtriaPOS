import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../di/pos_composition.dart';
import '../export/qr_labels_pdf.dart';
import '../theme/atria_touch_targets.dart';
import '../menu/pos_menu_ui.dart';
import '../util/api_failure_handler.dart';
import 'product_create_screen.dart';
import 'product_detail_screen.dart';
import 'store_product_categories_screen.dart';

class ProductStockListScreen extends StatefulWidget {
  const ProductStockListScreen({super.key, required this.composition});

  final PosComposition composition;

  @override
  State<ProductStockListScreen> createState() => _ProductStockListScreenState();
}

class _ProductStockListScreenState extends State<ProductStockListScreen> {
  List<ProductResponse> _all = [];
  List<ProductResponse> _visible = [];
  final _queryController = TextEditingController();
  final Set<String> _selectedIds = {};
  bool _loading = true;
  String? _error;
  PosTemplateId _templateId = PosTemplateId.atriaPos;
  bool _templateResolved = false;

  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    final templateId = await widget.composition.resolveActiveTemplateId();
    if (!mounted) return;
    setState(() => _templateId = templateId);
    await _load();
    if (!mounted) return;
    setState(() => _templateResolved = true);
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.composition.productService.listStoreProducts(
      widget.composition.requireStoreId,
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<ListStoreProductsResponse>(data: final data):
        setState(() {
          _all = data.items;
          _visible = data.items;
          _loading = false;
        });
      case ApiFailure<ListStoreProductsResponse>(error: final e):
        if (handleApiFailure(context, widget.composition, e)) return;
        setState(() {
          _error = e.message;
          _loading = false;
        });
    }
  }

  void _applyFilter(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _visible = _all;
      } else {
        _visible = _all.where((p) => p.name.toLowerCase().contains(q)).toList();
      }
    });
  }

  void _toggleSelection(String id, bool? selected) {
    setState(() {
      if (selected == true) {
        _selectedIds.add(id);
      } else {
        _selectedIds.remove(id);
      }
    });
  }

  Future<void> _exportPdf() async {
    final selected = _all.where((p) => _selectedIds.contains(p.id)).toList();
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione al menos un producto.')),
      );
      return;
    }
    await exportQrLabelsPdf(context, selected);
  }

  Future<void> _openCreateProduct() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProductCreateScreen(composition: widget.composition),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  bool get _showNewProduct {
    final role = widget.composition.sessionProvider.current?.role;
    if (role == null) return false;
    return canCreateProduct(role, _templateId);
  }

  @override
  Widget build(BuildContext context) {
    if (!_templateResolved) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock de productos'),
        actions: [
          if (_showNewProduct) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: OutlinedButton.icon(
                key: const Key('product_stock_categories_button'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StoreProductCategoriesScreen(
                        composition: widget.composition,
                      ),
                    ),
                  );
                },
                style: atriaOutlinedButtonStyle(cs: scheme),
                icon: const Icon(Icons.category_outlined, size: 20),
                label: const Text('Categorías'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                key: const Key('product_stock_new_button'),
                onPressed: _openCreateProduct,
                style: atriaFilledButtonStyle(
                  cs: scheme,
                  background: scheme.secondary,
                  foreground: scheme.onSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ).copyWith(
                  minimumSize: WidgetStateProperty.all(
                    const Size(0, kAppBarActionButtonHeight),
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Nuevo producto'),
              ),
            ),
          ],
          IconButton(
            key: const Key('product_stock_export_pdf'),
            tooltip: 'Exportar etiquetas PDF',
            onPressed: _selectedIds.isEmpty ? null : _exportPdf,
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              key: const Key('product_stock_filter_field'),
              controller: _queryController,
              decoration: const InputDecoration(
                labelText: 'Filtrar por nombre',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _applyFilter,
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Expanded(child: Center(child: Text(_error!)))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: _visible.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 48),
                          Center(
                            child: Text(
                              'Sin productos en el catálogo.',
                              key: Key('product_stock_empty'),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        key: const Key('product_stock_list'),
                        itemCount: _visible.length,
                        itemBuilder: (context, index) {
                          final p = _visible[index];
                          return CheckboxListTile(
                            key: Key('product_stock_row_${p.id}'),
                            value: _selectedIds.contains(p.id),
                            onChanged: (v) => _toggleSelection(p.id, v),
                            title: Text(p.name),
                            subtitle: Text(
                              [
                                if (p.catalogHidden) 'Oculto en Vender',
                                '\$${p.salePriceClp} · stock ${p.stock}',
                              ].join(' · '),
                            ),
                            secondary: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  key: Key('product_detail_button_${p.id}'),
                                  tooltip: 'Ver ficha',
                                  icon: const Icon(Icons.info_outline),
                                  onPressed: () async {
                                    final refreshed =
                                        await Navigator.of(context).push<bool>(
                                      MaterialPageRoute<bool>(
                                        builder: (_) => ProductDetailScreen(
                                          composition: widget.composition,
                                          product: p,
                                        ),
                                      ),
                                    );
                                    if (refreshed == true && mounted) {
                                      await _load();
                                    }
                                  },
                                ),
                                const Icon(Icons.inventory_2_outlined),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              key: const Key('product_stock_labels_hint'),
              'PDF con código de barras y/o QR del producto (grilla A4).',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}