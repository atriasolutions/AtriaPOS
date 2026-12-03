# 40 — Gate emisión SII producción (R15)

**Estado:** **Cerrado** (261–267 ✅, 2026-12-03).  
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
| Guía jornada supervisor prod | 265 ✅ |
| Ejecución piloto campo prod | 266 ✅ |
| Cierre documental | 267 ✅ |

## Fuera de alcance

- Transbank live, fiado, ERP, omnicanal.
- Certificados, CAF prod, capturas con PII en repositorio.
- Kora emisor DTE obligatorio.
- `SII_AMBIENTE=prod` en CI o en defines versionados en git.
- SMTP/WhatsApp SDK en núcleo (DEC-085 / adaptadores R14).
- Cambios contrato API pública sin ADR explícito.

## DoD gate (SC-267-DOC)

- [x] DEC-090 en doc 16 (SLICE-262).
- [x] SLICE-263: índice R15 enlaza R3, R13, gate0 y activación prod.
- [x] SLICE-264: plantilla evidencia prod (local; sin secretos en commit).
- [x] SLICE-265: guía supervisor (prod, cola DTE, boleta adaptador, rollback).
- [x] SLICE-266: evidencia campo **CERRADO** (local).
- [x] Filas 261–267 ✅ en doc 10.
- [x] Acceptance `slice_267_cierre_gate_r15.md`.
- [x] Este archivo y plan 40 en estado **cerrado**.

## Próximo programa sugerido

1. Activación prod en tienda vía [`runbooks/r15-sii-produccion-indice.md`](../runbooks/r15-sii-produccion-indice.md) (operación local).
2. Adaptadores SMTP/WA reales o Transbank live → nuevo gate + DEC en doc 10.
3. Backlog marco [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md).

## Referencias

- DEC-089…090: [`16-registro-decisiones.md`](16-registro-decisiones.md)  
- Acceptance: `test/acceptance/slice_261_gate_prep_r15.md` … `slice_267_cierre_gate_r15.md`