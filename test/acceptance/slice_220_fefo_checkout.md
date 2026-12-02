# SLICE-220 — FEFO en checkout (RF-085 ext.)

| ID | Criterio |
|----|----------|
| SC-220-01 | Venta consume lotes en orden FEFO (caducidad más próxima primero) |
| SC-220-02 | Cantidad mayor que stock por lote → `STOCK_INSUFICIENTE` |
| SC-220-03 | SKU sin saldos por lote activos: checkout sin cambio de comportamiento |

## Automatizado

`packages/core/test/application/product_lot_fefo_checkout_test.dart`

## Nota

Anulación con lotes: SLICE-230 (`slice_230_fefo_void.md`).