import 'package:core/api/api.dart';
import 'package:flutter/material.dart';

/// Diálogo v1: % fijo o pack 2×1 (RF-033).
Future<ApplyCartPromotionRequest?> showCartLinePromoDialog(
  BuildContext context, {
  required String lineId,
}) {
  return showDialog<ApplyCartPromotionRequest>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const Key('cart_line_promo_dialog'),
      title: const Text('Promoción en línea'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Descuento porcentaje'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final p in const [10, 20])
                ActionChip(
                  key: Key('promo_percent_chip_$p'),
                  label: Text('$p %'),
                  onPressed: () => Navigator.of(ctx).pop(
                    ApplyCartPromotionRequest.linePercent(
                      lineId: lineId,
                      promoId: 'pct$p',
                      percent: p,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Pack mismo producto'),
          const SizedBox(height: 8),
          ActionChip(
            key: const Key('promo_pack_2x1_chip'),
            label: const Text('2×1 (paga 2, lleva 3)'),
            onPressed: () => Navigator.of(ctx).pop(
              ApplyCartPromotionRequest.packNxM(
                lineId: lineId,
                promoId: 'pack2x1',
                nPaid: 2,
                mFree: 1,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('promo_dialog_cancel'),
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    ),
  );
}