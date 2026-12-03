# 37 — Gate R3 fiscal núcleo

**Estado:** **Cerrado** (242–248 ✅, 2026-12-03).  
**Prerrequisito:** Prep R3 cerrado — gate [`36`](36-gate-r3-prep.md), SLICE-240–241 ✅.  
**Plan madre:** [`21-plan-revision-3.md`](21-plan-revision-3.md).

## Objetivo

Cerrar el programa **emisión SII desde núcleo POS**: cola operativa, gateway configurable, activación en tienda documentada, complemento Kora opcional, RF-052 al final.

## Alcance in

| Tema | Slice |
|------|-------|
| DEC-082 + plan + filas doc 10 | 242 ✅ |
| Cola DTE reintentos / UI supervisor | 243 ✅ |
| Gateway replay en CI; doc `SII_GATEWAY` | 244 ✅ |
| Runbook cert tienda | 245 ✅ |
| Stub complemento venta emitida | 246 ✅ |
| RF-052 envío boleta | 247 ✅ |
| Cierre documental | 248 ✅ |

## Fuera de alcance

- Certificados o API keys en repositorio.
- Transbank terminal live.
- Fiado, cotizaciones, ERP, omnicanal.
- Kora obligatorio para vender.
- Sustituir `DteGateway` por API Kora en checkout.

## DoD gate (SC-248-DOC)

- [x] DEC-082 en doc 16 (SLICE-242).
- [x] SLICE-243: cola DTE comportamiento + UI supervisor.
- [x] SLICE-244: replay en tests/CI; documentación activación modo.
- [x] SLICE-245: runbook tienda sin secretos en repo.
- [x] SLICE-246: complemento opcional; núcleo verde sin Kora.
- [x] SLICE-247: RF-052 según contrato acordado.
- [x] Filas 242–248 ✅ en doc 10.
- [x] Este archivo y plan [`21`](21-plan-revision-3.md) en estado cerrado.
- [x] Acceptance `test/acceptance/slice_248_cierre_gate_r3.md`.

## Próximo programa sugerido

1. Piloto **SII live** en tienda vía runbook [`r3-activacion-cert-tienda.md`](../runbooks/r3-activacion-cert-tienda.md) (sin secretos en repo).  
2. Adaptador real **BoletaDeliveryPort** cuando exista proveedor (post DEC-085).  
3. Nuevo gate solo con DEC y filas en doc 10 ([`33`](33-backlog-marco-nucleo.md)).

## Referencias

- DEC-082…085: [`16-registro-decisiones.md`](16-registro-decisiones.md)  
- Esbozo: [`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md)  
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)  
- Acceptance: `test/acceptance/slice_242_gate_r3.md` … `slice_248_cierre_gate_r3.md`