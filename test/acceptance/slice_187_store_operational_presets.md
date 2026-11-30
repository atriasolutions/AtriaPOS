# SLICE-187 — Presets rubro (core)

**RF:** RF-099 · **Prerrequisito:** SLICE-186.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-187-01 | `retail_alimentos` activa guía/lote, caducidad, cierre, DTE | `apply_store_operational_preset_test` |
| SC-187-02 | `presetId` desconocido → `VALIDACION` | `apply_store_operational_preset_test` |
| SC-187-03 | Cajero → `PERMISO_DENEGADO` | `apply_store_operational_preset_test` |
| SC-187-04 | Catálogo `mayorista` incluye vendedor | `store_operational_preset_test` |
| SC-187-API-01 | Lista 4 presets | `store_operational_preset_api_test` |
| SC-187-API-02 | Apply preserva `ATRIA_POS` | `store_operational_preset_api_test` |
| SC-187-API-03 | Preset inválido → 400 | `store_operational_preset_api_test` |

## Handoff SLICE-188

- UI dueño «Aplicar preset» con diff y confirmación.
- Usar `StoreService.listStoreOperationalPresets` / `applyStoreOperationalPreset`.