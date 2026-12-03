# 38 — Revisión R13 · Piloto emisión SII certificación

**Estado:** Gate R13 **cerrado** (249–254 ✅, 2026-12-03).  
**Prerrequisito:** R3 ✅ (242–248, [`37-gate-r3.md`](37-gate-r3.md)); piloto R10 ✅ (223–228, DTE fake); runbook activación [`r3-activacion-cert-tienda.md`](../runbooks/r3-activacion-cert-tienda.md).  
**Gate:** [`38-gate-piloto-sii-cert.md`](38-gate-piloto-sii-cert.md).  
**DEC:** [`decisiones/DEC-086-piloto-sii-cert.md`](decisiones/DEC-086-piloto-sii-cert.md).

## Objetivo

Ejecutar y documentar un **piloto reproducible** de emisión DTE **live** en ambiente **certificación SII**, con evidencia, cola operativa post-R3 y rollback a `fake` — sin secretos en el repositorio.

## Exclusiones

SII producción, Kora emisor obligatorio, Transbank live, SMTP/WhatsApp real (DEC-085), certificados en git, cambios de contrato API salvo bug P0 documentado.

```mermaid
flowchart LR
  s249[249_gate]
  s250[250_indice]
  s251[251_evidencia]
  s252[252_guia]
  s253[253_piloto]
  s254[254_cierre]
  s249 --> s250 --> s251 --> s252 --> s253 --> s254
```

## Slices (doc 10)

| # | Slice | Capa | Entregable | DEC / RF | DoD |
|---|-------|------|------------|----------|-----|
| 249 | SLICE-249 | Docs | Gate + DEC-086 + filas 249–254 | DEC-086 | SC-249-DOC ✅ |
| 250 | SLICE-250 | Ops | Índice unificado piloto cert | DEC-086 | SC-250-OPS ✅ |
| 251 | SLICE-251 | Ops | Plantilla evidencia R13 | RF-003 | SC-251-OPS ✅ |
| 252 | SLICE-252 | Docs | Guía jornada supervisor cert | RF-051, RF-052 | SC-252-DOC ✅ |
| 253 | SLICE-253 | Ops | Piloto campo (manual) | — | SC-253-PILOT ✅ |
| 254 | SLICE-254 | Docs | Cierre gate R13 | — | SC-254-DOC ✅ |

**Código producto:** no planificado en R13; reservado solo para script de validación de defines sin secretos si el gate lo exige.

## Runbooks

| Tema | Archivo |
|------|---------|
| Índice piloto cert R13 | [`runbooks/r13-piloto-sii-cert-indice.md`](../runbooks/r13-piloto-sii-cert-indice.md) |
| Índice SII (legacy) | [`runbooks/sii-piloto-indice.md`](../runbooks/sii-piloto-indice.md) |
| Activación tienda post-R3 | [`runbooks/r3-activacion-cert-tienda.md`](../runbooks/r3-activacion-cert-tienda.md) |
| Modos gateway | [`runbooks/r3-dte-gateway-modos.md`](../runbooks/r3-dte-gateway-modos.md) |
| Certificación detalle | [`runbooks/sii-cert.md`](../runbooks/sii-cert.md) |
| Evidencia | [`runbooks/sii-cert-pilot-evidence.md`](../runbooks/sii-cert-pilot-evidence.md) |
| Jornada supervisor | [`runbooks/r13-jornada-supervisor-cert.md`](../runbooks/r13-jornada-supervisor-cert.md) |

## DoD apertura (SLICE-249)

- [x] DEC-086 en doc 16 + ADR.
- [x] Filas 249–254 en doc 10.
- [x] Gate [`38-gate-piloto-sii-cert.md`](38-gate-piloto-sii-cert.md).
- [x] Acceptance `slice_249_gate_piloto_sii.md`.
- [x] Sin código producto 250+ en commit SLICE-249.

## DoD cierre (SLICE-254)

- [x] SLICE-250…253: runbooks + acceptance + evidencia CERRADO.
- [x] Filas 249–254 ✅ en doc 10.
- [x] Gate [`38-gate-piloto-sii-cert.md`](38-gate-piloto-sii-cert.md) y este plan en estado **cerrado**.
- [x] Acceptance `slice_254_cierre_gate_r13.md`.

## Referencias

- Plan entregas: [`10-plan-entregas.md`](10-plan-entregas.md) filas 249–254
- Fiscal núcleo: [`21-plan-revision-3.md`](21-plan-revision-3.md)
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)