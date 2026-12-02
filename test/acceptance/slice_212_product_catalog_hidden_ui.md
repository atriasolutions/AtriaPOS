# SLICE-212 — UI ocultar SKU (POS)

**RF:** RF-106, DEC-035  
**Depende:** SLICE-211 (core)

## Criterios

| ID | Dado | Cuando | Entonces |
|----|------|--------|----------|
| SC-212-UI-01 | supervisor en ficha producto | activa «Ocultar en Vender» y confirma | no aparece en búsqueda de Vender; listado muestra estado |
| SC-212-UI-02 | cajero en ficha | — | no ve interruptor de visibilidad |
| SC-212-UI-03 | producto oculto | lista stock | subtítulo «Oculto en Vender» |

## Evidencia

- `apps/pos_app/test/product_catalog_hidden_ui_e2e_test.dart`
- Ficha: `ProductDetailScreen` (`product_catalog_hidden_switch`)
- Ingreso/ajuste: `searchProducts(..., includeCatalogHidden: true)`

## UI

- Confirmación al ocultar (sin borrado físico).
- Mensajes en español Chile.