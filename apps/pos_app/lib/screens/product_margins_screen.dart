import 'package:core/api/api.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';

class ProductMarginsScreen extends StatefulWidget {
  const ProductMarginsScreen({super.key, required this.composition});

  final PosComposition composition;

  @override
  State<ProductMarginsScreen> createState() => _ProductMarginsScreenState();
}

class _ProductMarginsScreenState extends State<ProductMarginsScreen> {
  ProductMarginsResponse? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.composition.productService
        .listProductMargins(widget.composition.requireStoreId);
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<ProductMarginsResponse>(data: final data):
        setState(() {
          _data = data;
          _loading = false;
        });
      case ApiFailure<ProductMarginsResponse>(error: final e):
        setState(() {
          _error = e.message;
          _loading = false;
        });
    }
  }

  String _formatClp(int? value) {
    if (value == null) return 'Sin dato';
    return '\$$value';
  }

  String _formatMargin(ProductMarginItemResponse item) {
    if (item.marginClp == null || item.marginPercent == null) {
      return 'Sin dato';
    }
    return '\$${item.marginClp} (${item.marginPercent} %)';
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: const Text('Margen por producto')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _loading
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : _error != null
                ? ListView(
                    children: [
                      const SizedBox(height: 48),
                      Center(child: Text(_error!)),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        key: const Key('product_margins_hint'),
                        'Margen en pesos = venta − costo. '
                        'Porcentaje sobre precio de venta. '
                        'SKUs con costo: ${data!.withCostCount} de ${data.items.length}.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      if (data.items.isEmpty)
                        const Text(
                          key: Key('product_margins_empty'),
                          'No hay productos en catálogo.',
                        )
                      else
                        for (final item in data.items)
                          ListTile(
                            key: Key('product_margin_row_${item.productId}'),
                            title: Text(item.name),
                            subtitle: Text(
                              'Venta ${_formatClp(item.salePriceClp)} · '
                              'Costo ${_formatClp(item.costClp)}',
                            ),
                            trailing: Text(
                              key: Key('product_margin_value_${item.productId}'),
                              _formatMargin(item),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                    ],
                  ),
      ),
    );
  }
}