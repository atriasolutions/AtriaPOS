# SLICE-218 — Peso y dimensiones (RF-109)

| ID | Criterio |
|----|----------|
| SC-218-01 | `SetProductPhysicalSpecs` persiste gramos y cm |
| SC-218-02 | Medidas negativas → `VALIDACION` |
| SC-218-03 | Limpiar medidas con valores nulos |
| SC-218-04 | Sin `configurarCatalogo` → `PROHIBIDO` |
| SC-218-05 | `AddCartLine` ignora peso (venta por unidades) |

## Automatizado

- `packages/core/test/application/set_product_physical_specs_test.dart`
- `packages/core/test/api/product_service_test.dart` (SC-218-API)
- `packages/adapters/test/drift_product_repository_test.dart` (SC-218-01 Drift)