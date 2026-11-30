# SLICE-192 — Preset `negocio_barrio`

RF-099 / doc 24 §fase 2. Prerrequisito: SLICE-191.

## SC-192-01 — Bundle en registry

```gherkin
Dado el catálogo de presets
Cuando resuelvo negocio_barrio
Entonces overrides: barcodeRequired, guía/lote, caducidad ingreso, DTE ON, cierre inventario OFF
```

## SC-192-02 — Apply dueño

```gherkin
Dado dueño de tienda
Cuando aplica preset negocio_barrio
Entonces feature barcodeRequiredCatalog y trazabilidad ingreso; sin inventoryClose
```

## SC-192-API-01 — Listado API

```gherkin
Cuando listo presets
Entonces incluye negocio_barrio (5 presets)
```

Tests: `store_operational_preset_test`, `apply_store_operational_preset_test`, `store_operational_preset_api_test`.