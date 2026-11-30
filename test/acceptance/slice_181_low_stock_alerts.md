# SLICE-181 — Alertas stock bajo (core)

**RF:** RF-022 · **Prerrequisito:** SLICE-176 (gate RF-022 vs RF-087).

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-181-01 | Lista bajo umbral efectivo | `list_low_stock_alerts_test` |
| SC-181-02 | Umbral custom por producto | `list_low_stock_alerts_test` |
| SC-181-03 | Sin sesión → credencial | `list_low_stock_alerts_test` |
| SC-181-04 | Orden stock ascendente | `list_low_stock_alerts_test` |
| SC-181-05 | Checkout devuelve alertas de líneas afectadas | `sale_service_test` |
| SC-181-API-01 | `ProductService.listLowStockAlerts` | `low_stock_alerts_api_test` |
| SC-181-API-02 | API sin sesión 401 | `low_stock_alerts_api_test` |

## Handoff SLICE-182

UI: badge/lista en Vender u operación; consumir `listLowStockAlerts` y `CheckoutResponse.lowStockAlertsAfterSale`.