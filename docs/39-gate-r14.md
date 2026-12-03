# 39 — Gate complementos productivos (R14)

**Estado:** **Cerrado** (255–260 ✅, 2026-12-03).  
**Prerrequisito:** Prep R14 cerrado — [`39-gate-r14-prep.md`](39-gate-r14-prep.md), SLICE-255 ✅.  
**Plan madre:** [`39-plan-complementos-r14.md`](39-plan-complementos-r14.md).

## Objetivo

Cerrar adaptadores opcionales post-venta (`BoletaDelivery`, `SaleEmittedComplement`) sin acoplar Kora al checkout ni al `DteGateway`.

## Alcance in

| Tema | Slice |
|------|-------|
| DEC-087 prep + DEC-088 | 255–256 ✅ |
| BoletaDelivery adaptador file/http | 257 ✅ |
| SaleEmitted HTTP complement | 258 ✅ |
| Runbook config complementos tienda | 259 ✅ |
| Cierre documental | 260 ✅ |

## Fuera de alcance

- Sustituir `DteGateway` por Kora emisor.
- SII producción, Transbank live, fiado, ERP, omnicanal.
- API keys, tokens o URLs con secretos en repositorio u OpenAPI.
- SMTP/WhatsApp SDK embebido en núcleo.

## DoD gate (SC-260-DOC)

- [x] DEC-088 en doc 16 (SLICE-256).
- [x] SLICE-257: BoletaDelivery file/http + factory; núcleo default noop.
- [x] SLICE-258: SaleEmitted HTTP; fallo no bloquea venta.
- [x] SLICE-259: runbook `BOLETA_DELIVERY` / webhook sin secretos en git.
- [x] Filas 255–260 ✅ en doc 10.
- [x] Acceptance `slice_260_cierre_gate_r14.md`.
- [x] Este archivo y plan 39 en estado **cerrado**.

## Próximo programa sugerido

1. Activar complementos en tienda con [`r14-activacion-complementos-tienda.md`](../runbooks/r14-activacion-complementos-tienda.md) (default sigue `noop`).
2. SII **producción** → programa R15 cerrado [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md); SMTP/WA real → nuevo gate + DEC.
3. Backlog marco [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md).

## Referencias

- DEC-087…088: [`16-registro-decisiones.md`](16-registro-decisiones.md)
- Acceptance: `test/acceptance/slice_255_*` … `slice_260_cierre_gate_r14.md`