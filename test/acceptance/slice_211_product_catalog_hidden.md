# SLICE-211 — Soft delete producto (core)

**RF:** RF-106, DEC-035  
**Estado:** Cerrado (core + UI en SLICE-212)

## Criterios

| ID | Dado | Cuando | Entonces |
|----|------|--------|----------|
| SC-211-01 | SKU visible | supervisor marca `catalogHidden: true` | no aparece en `SearchProducts` / búsqueda API Vender |
| SC-211-02 | SKU oculto | consulta listado catálogo | sigue listado con flag; `findById` intacto |
| SC-211-03 | SKU oculto | búsqueda con `excludeCatalogHidden: false` | incluido (ingreso/ajuste) |
| SC-211-04 | SKU oculto | `AddCartLine` por id | `NO_ENCONTRADO` |
| SC-211-05 | cajero | ocultar SKU | `PROHIBIDO` |
| SC-211-06 | SKU oculto | `catalogHidden: false` | vuelve a búsqueda Vender |

## Evidencia automatizada

- `packages/core/test/application/set_product_catalog_hidden_test.dart`
- `packages/core/test/api/product_service_test.dart` (SC-211-API)
- `packages/adapters/test/drift_product_repository_test.dart` (SC-211-01 Drift)

## Esquema

- Drift `products.catalog_hidden` (schema 31), default `false`.