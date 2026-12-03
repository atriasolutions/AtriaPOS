# 40 — Revisión R15 · Emisión SII producción

**Estado:** Gate R15 **abierto** (262–267; apertura SLICE-262 ✅).  
**Prerrequisito:** R13 cert cerrado; evidencia cert **CERRADO** en tienda piloto; [`gate0-slice8b-piloto.md`](../gate0-slice8b-piloto.md) vigente.  
**Gate:** [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md).  
**DEC prep:** [`decisiones/DEC-089-gate-prep-r15-sii-produccion.md`](decisiones/DEC-089-gate-prep-r15-sii-produccion.md).  
**DEC frontera:** [`decisiones/DEC-090-r15-sii-produccion-frontera.md`](decisiones/DEC-090-r15-sii-produccion-frontera.md).

## Objetivo

Documentar y ejecutar el **paso a producción** de emisión DTE con el núcleo POS, con evidencia, rollback y runbooks — sin secretos en el repositorio.

## DEC-090 (resumen)

1. `SII_AMBIENTE=prod` solo en tienda con R13 CERRADO + Gate 0; CI sin prod.  
2. `SII_GATEWAY=live` + cola DEC-083; CAF prod local.  
3. Rollback a cert/fake documentado en runbooks R15 (263–265).  
4. Sin cambios contrato API en apertura gate.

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
| 267 | SLICE-267 | Docs | Cierre gate R15 | — | SC-267-DOC |

**Código producto:** no planificado en R15; runbooks y evidencia en 263–266.

## DoD apertura (SLICE-262)

- [x] DEC-090 en doc 16 + ADR.
- [x] Filas 262–267 confirmadas en doc 10.
- [x] Gate [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md) **abierto**.
- [x] Acceptance `slice_262_gate_r15.md`.
- [x] Sin `SII_AMBIENTE=prod` en commit SLICE-262.

## DoD cierre (SLICE-267)

- [ ] SLICE-263…266: runbooks + acceptance + evidencia CERRADO.
- [ ] Filas 262–267 ✅ en doc 10.
- [ ] Gate y este plan en estado **cerrado**.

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
- Modos gateway: [`../runbooks/r3-dte-gateway-modos.md`](../runbooks/r3-dte-gateway-modos.md)  
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)  
- Acceptance apertura: `test/acceptance/slice_262_gate_r15.md`