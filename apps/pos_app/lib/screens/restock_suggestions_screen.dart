import 'package:core/api/api.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';

class RestockSuggestionsScreen extends StatefulWidget {
  const RestockSuggestionsScreen({super.key, required this.composition});

  final PosComposition composition;

  @override
  State<RestockSuggestionsScreen> createState() =>
      _RestockSuggestionsScreenState();
}

class _RestockSuggestionsScreenState extends State<RestockSuggestionsScreen> {
  RestockSuggestionsResponse? _data;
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
        .listRestockSuggestions(widget.composition.requireStoreId);
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<RestockSuggestionsResponse>(data: final data):
        setState(() {
          _data = data;
          _loading = false;
        });
      case ApiFailure<RestockSuggestionsResponse>(error: final e):
        setState(() {
          _error = e.message;
          _loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de reposición')),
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
                        key: const Key('restock_suggestions_hint'),
                        'Cantidad sugerida = umbral − stock. No es orden de compra.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      if (data!.items.isEmpty)
                        const Text(
                          key: Key('restock_suggestions_empty'),
                          'Nada que reponer: ningún SKU está bajo el umbral.',
                        )
                      else
                        for (final item in data.items)
                          ListTile(
                            key: Key('restock_row_${item.productId}'),
                            title: Text(item.name),
                            subtitle: Text(
                              'Stock ${item.stock} · umbral ${item.lowStockThreshold}',
                            ),
                            trailing: Text(
                              key: Key('restock_qty_${item.productId}'),
                              'Pedir ${item.suggestedQty}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                    ],
                  ),
      ),
    );
  }
}
