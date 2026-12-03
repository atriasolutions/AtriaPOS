# 35 — Gate R12 catálogo y operación

**Estado:** **Cerrado** (235–239 ✅, 2026-12-03).  
**Prerrequisito:** R11 ✅ (229–233, [`34-gate-r11.md`](34-gate-r11.md)).  
**Plan madre:** [`35-esbozo-revision-r12.md`](35-esbozo-revision-r12.md).

## Objetivo

Cerrar la cola **catálogo / cobro mostrador** del backlog núcleo (doc 33 B-3…B-5, C-2) sin CRM, BI ni fiscal live.

## Alcance in

| Tema | Slice | DEC |
|------|-------|-----|
| PLU corto + búsqueda Vender | 235 ✅ | DEC-077 |
| Costo + margen supervisor | 236 ✅ | DEC-078 |
| Clientes habituales factura (lista cobro) | 237 ✅ | DEC-079 |
| Barcode en PDF etiquetas | 238 ✅ | DEC-080 (enmienda DEC-051) |
| Cierre documental | 239 ✅ | — |

**Paralelo (fuera filas R12 en doc 35, ya en doc 10):** SLICE-234 companion foto preview+armed (RF-098) — no bloquea este gate.

## Fuera de alcance

- e2e masivo `pos_app` / CI rojo (backlog **A-2** doc 33).
- ~~RF-052 envío boleta stub~~ → R3 SLICE-247 ✅ (proveedor real fuera de MVP).
- Emisión SII **live** en piloto tienda (fuera de gate R12; runbook R3).
- Fiado, loyalty, cotizaciones, OC proveedor (marco 00/04).
- Venta por peso, variantes talla-color (DEC-009-R9).

## DoD gate (SC-239-DOC)

- [x] DEC-077…080 en doc 16 y ADR.
- [x] SLICE-235…238: tests SC-* verdes + acceptance en `test/acceptance/`.
- [x] Filas 235–239 ✅ en doc 10.
- [x] Cola B-3…B-5 y C-2 actualizada en doc 33.
- [x] Este archivo y esbozo R12 en estado cerrado.

## Próximo programa sugerido

1. ~~Calidad **A-2**~~ → SLICE-240 ✅.  
2. ~~Prep y programa R3~~ → SLICE-241–248 ✅ / [`37-gate-r3.md`](37-gate-r3.md).  
3. Piloto SII live y backlog post-R3 → [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md).

## Referencias

- DEC-077…080: [`16-registro-decisiones.md`](16-registro-decisiones.md)  
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)  
- Acceptance: `test/acceptance/slice_235_plu_corto.md` … `slice_238_barcode_pdf_etiquetas.md`