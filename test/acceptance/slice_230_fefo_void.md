# SLICE-230 — Restaurar lotes FEFO al anular (RF-032 + RF-085)

| ID | Criterio |
|----|----------|
| SC-230-01 | Anulación de venta que consumió lotes FEFO restaura cada tramo (`lotRef` + cantidad) |
| SC-230-02 | SKU sin saldos por lote: anulación solo restaura `product.stock` (sin lotes) |

## Automatizado

`packages/core/test/application/product_lot_fefo_void_test.dart`  
`packages/adapters/test/drift_product_lot_fefo_void_test.dart`
