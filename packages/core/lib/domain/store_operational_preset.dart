import 'failures.dart';
import 'store_operational_overrides.dart';

/// Atajos RF-099 fase 2 (DEC-067). No cambian `posTemplateId`.
enum StoreOperationalPresetId {
  retailAlimentos('retail_alimentos'),
  farmacia('farmacia'),
  servicios('servicios'),
  mayorista('mayorista'),
  negocioBarrio('negocio_barrio');

  const StoreOperationalPresetId(this.apiValue);

  final String apiValue;

  static StoreOperationalPresetId parse(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final id in values) {
      if (id.apiValue == normalized) return id;
    }
    throw ValidationFailure('Preset no reconocido: $raw');
  }
}

class StoreOperationalPresetDefinition {
  const StoreOperationalPresetDefinition({
    required this.id,
    required this.displayName,
    required this.description,
    required this.overrides,
  });

  final StoreOperationalPresetId id;
  final String displayName;
  final String description;
  final StoreOperationalOverrides overrides;
}

/// Bundles documentados en doc 24 / ola-3 (SLICE-187).
class StoreOperationalPresetRegistry {
  static final List<StoreOperationalPresetDefinition> _catalog = [
    StoreOperationalPresetDefinition(
      id: StoreOperationalPresetId.retailAlimentos,
      displayName: 'Alimentos',
      description: 'Guía/lote, caducidad, cierre inventario y DTE.',
      overrides: const StoreOperationalOverrides(
        receiptRequiresGuiaLote: true,
        trackExpiryOnReceipt: true,
        inventoryCloseEnabled: true,
        dteEnabled: true,
      ),
    ),
    StoreOperationalPresetDefinition(
      id: StoreOperationalPresetId.farmacia,
      displayName: 'Farmacia / regulado',
      description: 'Caducidad, cierre inventario y DTE.',
      overrides: const StoreOperationalOverrides(
        trackExpiryOnReceipt: true,
        inventoryCloseEnabled: true,
        dteEnabled: true,
      ),
    ),
    StoreOperationalPresetDefinition(
      id: StoreOperationalPresetId.servicios,
      displayName: 'Servicios',
      description: 'Factura en cobro; sin cierre inventario completo.',
      overrides: const StoreOperationalOverrides(
        invoiceCheckoutEnabled: true,
        inventoryCloseEnabled: false,
      ),
    ),
    StoreOperationalPresetDefinition(
      id: StoreOperationalPresetId.mayorista,
      displayName: 'Mayorista empresas',
      description: 'Factura, guía/lote y código vendedor en cobro.',
      overrides: const StoreOperationalOverrides(
        sellerCodeRequired: true,
        invoiceCheckoutEnabled: true,
        receiptRequiresGuiaLote: true,
      ),
    ),
    StoreOperationalPresetDefinition(
      id: StoreOperationalPresetId.negocioBarrio,
      displayName: 'Negocio de barrio',
      description:
          'Almacén de barrio: código de barras obligatorio, guía/lote, caducidad en ingreso y DTE; cierre inventario desactivado.',
      overrides: const StoreOperationalOverrides(
        barcodeRequired: true,
        receiptRequiresGuiaLote: true,
        trackExpiryOnReceipt: true,
        inventoryCloseEnabled: false,
        dteEnabled: true,
      ),
    ),
  ];

  static List<StoreOperationalPresetDefinition> catalog() =>
      List.unmodifiable(_catalog);

  static StoreOperationalPresetDefinition resolve(StoreOperationalPresetId id) {
    for (final preset in _catalog) {
      if (preset.id == id) return preset;
    }
    throw ValidationFailure('Preset no disponible: ${id.apiValue}');
  }

  static StoreOperationalPresetDefinition resolveApi(String raw) =>
      resolve(StoreOperationalPresetId.parse(raw));
}