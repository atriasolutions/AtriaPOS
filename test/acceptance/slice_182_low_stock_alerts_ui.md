# SLICE-182 — UI alertas stock bajo (app)

**RF:** RF-022 · **Prerrequisito:** SLICE-181 (API-014).

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-182-UI-01 | Cajero ve badge con conteo en Vender | `low_stock_alerts_ui_e2e_test` |
| SC-182-UI-02 | Tap abre hoja con lista | `low_stock_alerts_ui_e2e_test` |
| SC-182-UI-03 | Post-checkout: aviso en diálogo venta | `low_stock_alerts_ui_e2e_test` |
| SC-182-UI-04 | Chip «Bajo» en resultados de búsqueda | `low_stock_alerts_ui_e2e_test` |

## Notas

- Barra Vender: `sale_low_stock_alerts_button` + `listLowStockAlerts`.
- Tras cobrar: `CheckoutResponse.lowStockAlertsAfterSale` en diálogo.

## Handoff SLICE-183

Cerrado: gate Ola 3 en `slice_183_gate_ola3.md`.