# 34 — Gate R11 paridad caja/inventario

**Estado:** **Abierto** (SLICE-229 ✅; 230–233 pendientes).  
**Prerrequisito:** R10 ✅ (223–228).  
**Plan madre:** [`34-esbozo-revision-r11.md`](34-esbozo-revision-r11.md).

## Objetivo

Cerrar paridad **una tienda**: void coherente con FEFO, hold de carrito por turno, lista de reposición desde umbral.

## Alcance in

| Tema | Slices |
|------|--------|
| DEC-075 + filas doc 10 | 229 |
| Restaurar lotes FEFO al anular | 230 |
| Hold carrito (máx. N/turno) | 231 |
| Sugerencias de reposición | 232 |
| Cierre documental | 233 |

## Fuera de alcance

- Cotización, preventa, OC a proveedores, fiado (DEC-068).
- Emisión SII live, cola DTE producción, Kora (`20b`).
- Transbank terminal live.
- PLU, margen RF-061, cliente habitual, e2e `pos_app` (cola [`33`](33-backlog-marco-nucleo.md)).

## DoD gate (SC-233-DOC)

- [x] DEC-075 en doc 16 (SLICE-229).
- [x] SLICE-230: anulación restaura lotes FEFO.
- [x] SLICE-231: hold según DEC-075.
- [x] SLICE-232: `listRestockSuggestions` sin OC.
- [ ] Filas 229–233 ✅ en doc 10.

## Referencias

- DEC-075: [`decisiones/DEC-075-r11-caja-inventario.md`](decisiones/DEC-075-r11-caja-inventario.md)
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)
