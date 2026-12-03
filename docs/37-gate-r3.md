# 37 — Gate R3 fiscal núcleo

**Estado:** **Abierto** (242 ✅ doc; 243–248 pendientes).  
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
| RF-052 envío boleta | 247 |
| Cierre documental | 248 |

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
- [ ] SLICE-247: RF-052 según contrato acordado.
- [ ] Filas 242–248 ✅ en doc 10.

## Referencias

- DEC-082: [`decisiones/DEC-082-r3-dte-frontera.md`](decisiones/DEC-082-r3-dte-frontera.md)
- Esbozo: [`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md)
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)
- Próximo slice activo: **SLICE-243**