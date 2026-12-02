# SLICE-216 — Foto local por SKU (core)

**RF:** RF-108  
**Estado:** Cerrado (UI en SLICE-217)

## Criterios

| ID | Entonces |
|----|----------|
| SC-216-01 | `SetProductPhoto` persiste `photoLocalPath` y bytes recuperables |
| SC-216-02 | Formato distinto de JPEG/PNG → `VALIDACION` |
| SC-216-03 | `ClearProductPhoto` limpia DB y almacén |
| SC-216-04 | Tamaño > 2 MB → `VALIDACION` |
| SC-216-05 | Cajero → `PROHIBIDO` |

## Evidencia

- `packages/core/test/application/set_product_photo_test.dart`
- `packages/core/test/api/product_service_test.dart` (SC-216-API)
- `packages/adapters/test/drift_product_repository_test.dart`
- Drift schema v32: `products.photo_local_path`