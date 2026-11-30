import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';

/// Líneas de diff legibles para confirmar preset (SLICE-188).
List<String> buildPresetDiffLines({
  required StoreOperationalOverridesDto? current,
  required String presetId,
}) {
  final preset = StoreOperationalPresetRegistry.resolveApi(presetId);
  final patch = preset.overrides;
  final lines = <String>[];

  void compare(String label, bool? next, bool? cur) {
    if (next == null) return;
    if (next == cur) return;
    final from = _boolLabel(cur);
    final to = _boolLabel(next);
    lines.add('$label: $from → $to');
  }

  compare('Código vendedor en cobro', patch.sellerCodeRequired, current?.sellerCodeRequired);
  compare('Factura en cobro', patch.invoiceCheckoutEnabled, current?.invoiceCheckoutEnabled);
  compare('Transbank integrado', patch.transbankEnabled, current?.transbankEnabled);
  compare(
    'Código de barras obligatorio',
    patch.barcodeRequired,
    current?.barcodeRequired,
  );
  compare('Guía y lote en ingreso', patch.receiptRequiresGuiaLote, current?.receiptRequiresGuiaLote);
  compare('Caducidad en ingreso', patch.trackExpiryOnReceipt, current?.trackExpiryOnReceipt);
  compare('Cierre de inventario', patch.inventoryCloseEnabled, current?.inventoryCloseEnabled);
  compare('Emisión DTE', patch.dteEnabled, current?.dteEnabled);

  if (lines.isEmpty) {
    lines.add('Sin cambios respecto a la configuración actual.');
  }
  return lines;
}

String _boolLabel(bool? value) {
  if (value == null) return 'Por plantilla';
  return value ? 'Sí' : 'No';
}