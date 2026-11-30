import 'dart:async';

import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';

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

  @override
  void initState() {
    super.initState();
    unawaited(_load());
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
      appBar: AppBar(title: Text(p.name)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Stock actual: ${p.stock}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (p.brand != null && p.brand!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Marca: ${p.brand}'),
          ],
          if (p.categoryName != null && p.categoryName!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Categoría: ${p.categoryName}'),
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