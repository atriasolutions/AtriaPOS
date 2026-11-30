import 'package:core/api/api.dart';
import 'package:flutter/material.dart';

Future<void> showLowStockAlertsSheet(
  BuildContext context,
  List<LowStockAlertItemResponse> items,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      return SafeArea(
        child: Padding(
          key: const Key('low_stock_alerts_sheet'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Stock bajo (${items.length})',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Productos en o bajo el umbral configurado. Revise reposición.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      key: Key('low_stock_alert_row_${item.productId}'),
                      leading: Icon(
                        Icons.warning_amber_rounded,
                        color: scheme.tertiary,
                      ),
                      title: Text(item.name),
                      subtitle: Text(
                        'Stock ${item.stock} · umbral ${item.lowStockThreshold}',
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}