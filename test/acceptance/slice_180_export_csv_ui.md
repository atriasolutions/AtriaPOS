# SLICE-180 — UI export CSV ventas (app)

**RF:** RF-062 · **Prerrequisito:** SLICE-179 (API-013 `exportSales`).

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-180-UI-01 | Supervisor: menú export + generar/guardar CSV | `sales_export_ui_e2e_test`, `sales_export_screen_e2e_test` |
| SC-180-UI-02 | Cajero: sin ítem «Exportar ventas CSV» | `sales_export_ui_e2e_test` |

## Notas

- Guardado en `{Documentos}/exports` en desktop; en `flutter test` usa temp (`FLUTTER_TEST`).
- Permiso: `consultarReportes` (supervisor/dueño).

## Handoff SLICE-181

Cerrado: API-014 en `slice_181_low_stock_alerts.md`.