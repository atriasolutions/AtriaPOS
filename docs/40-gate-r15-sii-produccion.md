# 40 — Gate emisión SII producción (R15)

**Estado:** **Abierto** (262–267; apertura SLICE-262).  
**Prerrequisito:** Prep R15 cerrado — [`40-gate-r15-prep.md`](40-gate-r15-prep.md), SLICE-261 ✅; R13 cert ✅; DEC-089 y DEC-090.  
**Plan madre:** [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md).

## Objetivo

Cerrar el paso a **emisión DTE en ambiente producción SII** con evidencia, rollback y runbooks — sin ampliar el núcleo fiscal R3 en caliente.

## Alcance in

| Tema | Slice |
|------|-------|
| DEC-089 prep + DEC-090 frontera | 261–262 ✅ |
| Índice runbooks producción | 263 ✅ |
| Plantilla evidencia R15 | 264 ✅ |
| Guía jornada supervisor prod | 265 |
| Ejecución piloto campo prod | 266 |
| Cierre documental | 267 |

## Fuera de alcance

- Transbank live, fiado, ERP, omnicanal.
- Certificados, CAF prod, capturas con PII en repositorio.
- Kora emisor DTE obligatorio.
- `SII_AMBIENTE=prod` en CI o en defines versionados en git.
- SMTP/WhatsApp SDK en núcleo (DEC-085 / adaptadores R14).
- Cambios contrato API pública sin ADR explícito.

## DoD gate (SC-267-DOC) — cierre

- [ ] DEC-090 en doc 16 (SLICE-262).
- [x] SLICE-263: índice R15 enlaza R3, R13, gate0 y activación prod.
- [x] SLICE-264: plantilla evidencia prod (local; sin secretos en commit).
- [ ] SLICE-265: guía supervisor (prod, cola DTE, boleta adaptador, rollback).
- [ ] SLICE-266: evidencia campo **CERRADO** (local).
- [ ] Filas 262–267 ✅ en doc 10.
- [ ] Acceptance `slice_267_cierre_gate_r15.md`.
- [ ] Este archivo y plan 40 en estado **cerrado**.

## DoD apertura (SLICE-262) — cumplido

- [x] DEC-090 en doc 16 + ADR.
- [x] Filas 262–267 confirmadas en doc 10.
- [x] Gate abierto (este archivo).
- [x] Acceptance `slice_262_gate_r15.md`.
- [x] Sin `SII_AMBIENTE=prod` ni código 263+ en commit SLICE-262.

## Próximo slice activo

**SLICE-265** — guía jornada supervisor prod (`SC-265-DOC`).

## Referencias

- DEC-090: [`decisiones/DEC-090-r15-sii-produccion-frontera.md`](decisiones/DEC-090-r15-sii-produccion-frontera.md)  
- Piloto cert: [`38-plan-piloto-sii-cert.md`](38-plan-piloto-sii-cert.md)  
- Acceptance apertura: `test/acceptance/slice_262_gate_r15.md`