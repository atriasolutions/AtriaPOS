# Runbook — Fotos de producto (RF-108)

## Almacenamiento

- Ruta relativa en DB: `product-photos/{storeId}/{productId}.jpg|png`
- Raíz: mismo directorio que `atria_pos.sqlite` (carpeta de soporte de la app).
- **No** incluir en ZIP de respaldo R8 (solo SQLite); copiar carpeta `product-photos/` aparte si se migra de equipo.

## Límites (SLICE-216)

| Regla | Valor |
|-------|--------|
| Formatos | JPEG, PNG (validación por firma de archivo) |
| Tamaño máx. | 2 MB |

## API in-process

- `ProductService.setProductPhoto(storeId, productId, { imageBytes })`
- `ProductService.clearProductPhoto(...)`
- `ProductService.getProductPhotoBytes(...)`
- `ProductResponse.photoLocalPath` y `ProductSearchItem.photoLocalPath` en Vender.
- UI carga bytes con `ProductService.getProductPhotoBytes` (widget `ProductPhotoView`).

## Permisos

`configurarCatalogo` (supervisor/dueño).