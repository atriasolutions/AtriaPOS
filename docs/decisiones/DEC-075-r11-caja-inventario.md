# DEC-075 — R11 paridad caja/inventario (una tienda)

- **Estado:** Aceptado
- **Fecha:** 2026-12-02
- **Prioridad:** P1
- **Relacionado:** RF-032, RF-085, RF-030, RF-022, RF-087; SLICE-229–233

## Contexto

Post-R10 el núcleo cubre mostrador e inventario de una tienda. El inventario [`33-backlog-marco-nucleo.md`](../33-backlog-marco-nucleo.md) identifica huecos **dentro** de docs 00/04: anulación que no restaura tramos FEFO, hold de carrito, lista de reposición desde umbral. Hay que delimitarlos para no reabrir cotización, OC, fiado ni fiscal live.

## Opciones consideradas

| Opción | Pros | Contras |
|--------|------|---------|
| A — R11 acotado (hold + void lote + reposición) | Cierra deuda RF-032/085; paridad caja sin salir del marco | No cubre PLU/margen/e2e |
| B — Ampliar a PLU, margen, cliente habitual, e2e | Más paridad | Gate largo; mezcla calidad CI con producto |
| C — No hacer R11; ir a SII live (`20b`) | Fiscal | Deja inventario inconsistente al anular |

## Decisión

1. **Hold** no es cotización ni preventa: carros `held` ligados al **turno abierto**; tope **3** por turno; etiqueta libre; al **cerrar turno** se **descartan** (SLICE-231). Sin sync nube. Relaja DEC-011 (un flujo activo + hasta 3 en espera, in-memory).
2. **Reposición** no es orden de compra ni ficha de proveedor: cantidad sugerida = `max(0, umbral efectivo − stock)`.
3. **Void + lote** es **corrección** de RF-032 y RF-085: la anulación debe restaurar saldos de lote FEFO consumidos en el checkout (hoy solo `product.stock`; ver [`slice_220_fefo_checkout.md`](../../test/acceptance/slice_220_fefo_checkout.md)).

Programa activo: R11, slices 229–233. SII live / Kora siguen en [`20b`](../20b-esbozo-revision-3.md).

## Consecuencias

- Positivas: kardex coherente al anular; hold de rompefilas local; lista “pedir X” sin ERP.
- Negativas / deuda: PLU, RF-061, cliente habitual, RF-052 y e2e `pos_app` quedan en cola doc 33.

## Actualización de docs

- [x] docs/16 (fila DEC-075)
- [x] docs/34 plan y gate R11
- [x] docs/10 filas 229–233
- [x] docs/04 / 07 — hold (231) y void+lote (230); reposición en 232
