# SLICE-219 — Stock por lote (RF-085 ext.)

| ID | Criterio |
|----|----------|
| SC-219-01 | Ingreso con `lotRef` incrementa saldo por lote |
| SC-219-02 | Mismo lote normalizado acumula cantidad |
| SC-219-03 | Listado orden FEFO por `lotExpiry` |
| SC-219-04 | Sin `lotRef` no crea saldo por lote |
| SC-219-API | `listProductLotStock` tras ingreso |

## Automatizado

- `packages/core/test/application/product_lot_stock_test.dart`
- `packages/core/test/api/stock_receipt_api_test.dart`
- `packages/adapters/test/drift_product_lot_stock_test.dart`