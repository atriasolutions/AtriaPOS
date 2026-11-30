# SLICE-179 — Export CSV ventas (core)

**RF:** RF-062 · **Prerrequisito:** SLICE-174 (payment_summary multi-pago).

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-179-01 | CSV UTF-8 columnas RF-062 | `export_sales_csv_test` |
| SC-179-02 | `payment_summary` combinado | `export_sales_csv_test` |
| SC-179-03 | Rango > 31 días → VALIDACION | `export_sales_csv_test` |
| SC-179-04 | Cajero → PROHIBIDO | `export_sales_csv_test` |
| SC-179-05 | `rut_receptor` opcional | `export_sales_csv_test` |
| SC-179-API-01 | `ReportService.exportSales` | `report_service_test` |

## Handoff SLICE-180

Pantalla export en app: elegir rango, guardar archivo (Windows).