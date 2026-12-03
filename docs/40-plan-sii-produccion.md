# 40 — Revisión R15 · Emisión SII producción

**Estado:** Gate R15 **pendiente** (prep 261 ✅; apertura SLICE-262).  
**Prerrequisito:** R13 cert cerrado; evidencia cert **CERRADO** en tienda piloto; [`gate0-slice8b-piloto.md`](../gate0-slice8b-piloto.md) vigente.  
**Gate:** [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md) — **se crea en SLICE-262**.  
**DEC prep:** [`decisiones/DEC-089-gate-prep-r15-sii-produccion.md`](decisiones/DEC-089-gate-prep-r15-sii-produccion.md).

## Objetivo

Documentar y ejecutar el **paso a producción** de emisión DTE con el núcleo POS, con evidencia, rollback y runbooks — sin secretos en el repositorio.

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
| 261 | SLICE-261 | Docs | Gate prep R15 + DEC-089 | DEC-089 | SC-261-DOC |
| 262 | SLICE-262 | Docs | Plan R15 + apertura gate 40 | DEC-090 | SC-262-DOC |
| 263 | SLICE-263 | Ops | Índice runbooks producción | DEC-090 | SC-263-OPS |
| 264 | SLICE-264 | Ops | Plantilla evidencia R15 | RF-003 | SC-264-OPS |
| 265 | SLICE-265 | Docs | Guía jornada supervisor prod | RF-051 | SC-265-DOC |
| 266 | SLICE-266 | Ops | Piloto campo prod (manual) | — | SC-266-PILOT |
| 267 | SLICE-267 | Docs | Cierre gate R15 | — | SC-267-DOC |

**Código producto:** no planificado en R15 salvo script de validación de defines (sin secretos) si el gate lo exige en SLICE-262.

## DoD apertura (SLICE-262)

- [ ] DEC-090 en doc 16 + ADR.
- [ ] Filas 262–267 confirmadas en doc 10.
- [ ] Gate [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md).
- [ ] Sin `SII_AMBIENTE=prod` en commit SLICE-262 de CI.

## Referencias

- Piloto cert: [`38-plan-piloto-sii-cert.md`](38-plan-piloto-sii-cert.md)  
- Modos gateway: [`../runbooks/r3-dte-gateway-modos.md`](../runbooks/r3-dte-gateway-modos.md)  
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)