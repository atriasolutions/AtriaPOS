# 40 — Revisión R15 · Emisión SII producción

**Estado:** Gate R15 **cerrado** (261–267 ✅, 2026-12-03).  
**Prerrequisito:** R13 cert cerrado; evidencia cert **CERRADO**; [`gate0-slice8b-piloto.md`](../gate0-slice8b-piloto.md) vigente para tienda.  
**Gate:** [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md).  
**DEC prep:** [`decisiones/DEC-089-gate-prep-r15-sii-produccion.md`](decisiones/DEC-089-gate-prep-r15-sii-produccion.md).  
**DEC frontera:** [`decisiones/DEC-090-r15-sii-produccion-frontera.md`](decisiones/DEC-090-r15-sii-produccion-frontera.md).

## Objetivo

Documentar y ejecutar el **paso a producción** de emisión DTE con el núcleo POS, con evidencia, rollback y runbooks — sin secretos en el repositorio.

## DEC-090 (resumen)

1. `SII_AMBIENTE=prod` solo en tienda con R13 CERRADO + Gate 0; CI sin prod.  
2. `SII_GATEWAY=live` + cola DEC-083; CAF prod local.  
3. Rollback a cert/fake documentado en runbooks R15.  
4. Sin cambios contrato API en programa R15.

## Exclusiones

Transbank live, fiado, ERP, Kora emisor obligatorio, SMTP/WA nativo en núcleo, certificados en git.

```mermaid
flowchart LR
  s261[261_prep]
  s262[262_gate]
  s263[263_indice]
  s264[264_evidencia]
  s265[265_guia]
  s266[266_piloto]
  s267[267_cierre]
  s261 --> s262 --> s263 --> s264 --> s265 --> s266 --> s267
```

## Slices (doc 10)

| # | Slice | Capa | Entregable | DEC / RF | DoD |
|---|-------|------|------------|----------|-----|
| 261 | SLICE-261 | Docs | Gate prep R15 + DEC-089 | DEC-089 | SC-261-DOC ✅ |
| 262 | SLICE-262 | Docs | Plan R15 + apertura gate 40 | DEC-090 | SC-262-DOC ✅ |
| 263 | SLICE-263 | Ops | Índice runbooks producción | DEC-090 | SC-263-OPS ✅ |
| 264 | SLICE-264 | Ops | Plantilla evidencia R15 | RF-003 | SC-264-OPS ✅ |
| 265 | SLICE-265 | Docs | Guía jornada supervisor prod | RF-051 | SC-265-DOC ✅ |
| 266 | SLICE-266 | Ops | Piloto campo prod (manual) | — | SC-266-PILOT ✅ |
| 267 | SLICE-267 | Docs | Cierre gate R15 | — | SC-267-DOC ✅ |

## DoD cierre (SLICE-267)

- [x] SLICE-263…266: runbooks + acceptance + evidencia CERRADO.
- [x] Filas 261–267 ✅ en doc 10.
- [x] Gate [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md) y este plan en estado **cerrado**.
- [x] Acceptance `slice_267_cierre_gate_r15.md`.

## Runbooks

| Tema | Archivo |
|------|---------|
| Índice producción R15 | [`runbooks/r15-sii-produccion-indice.md`](../runbooks/r15-sii-produccion-indice.md) |
| Plantilla evidencia prod | [`runbooks/r15-piloto-campo-evidencia.md`](../runbooks/r15-piloto-campo-evidencia.md) |
| Jornada supervisor prod | [`runbooks/r15-jornada-supervisor-prod.md`](../runbooks/r15-jornada-supervisor-prod.md) |
| Cert (prerrequisito) | [`runbooks/r13-piloto-sii-cert-indice.md`](../runbooks/r13-piloto-sii-cert-indice.md) |
| Modos gateway | [`runbooks/r3-dte-gateway-modos.md`](../runbooks/r3-dte-gateway-modos.md) |

## Referencias

- Piloto cert: [`38-plan-piloto-sii-cert.md`](38-plan-piloto-sii-cert.md)  
- Plan entregas: [`10-plan-entregas.md`](10-plan-entregas.md) filas 261–267  
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)