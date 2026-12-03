# 35 — Revisión R12 · Catálogo y operación (post-R11)

**Estado:** **cerrado** — slices 235–239 ✅ (2026-12-03).  
**Cola origen:** [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md) B-3…B-5, C-2  
**Gate:** [`35-gate-r12.md`](35-gate-r12.md)

## Objetivo

PLU interno, margen por producto, clientes habituales en factura, barcode en PDF etiquetas.

## Slices (doc 10)

| # | Slice | Entregable |
|---|-------|------------|
| 235 | PLU corto | Campo + búsqueda Vender ✅ |
| 236 | Margen | Costo UI + reporte ✅ |
| 237 | Cliente factura lista | Dropdown cobro ✅ |
| 238 | Barcode PDF | Etiquetas A4 ✅ |
| 239 | Cierre gate R12 | `35-gate-r12.md` ✅ |

## Deuda post-R12 (doc 33)

- **A-2** e2e `pos_app` / CI local.  
- **C-1** RF-052 (con DTE live).  
- **C-3** programa fiscal `20b`.

## Referencias

- DEC-077…080 — doc 16  
- Acceptance — `test/acceptance/slice_235_*` … `slice_239_cierre_gate_r12.md`