# 38 — Gate piloto SII certificación (R13)

**Estado:** **Cerrado** (249–254 ✅, 2026-12-03).  
**Prerrequisito:** R3 ✅; R10 ✅; DEC-086 (SLICE-249).  
**Plan madre:** [`38-plan-piloto-sii-cert.md`](38-plan-piloto-sii-cert.md).

## Objetivo

Cerrar el piloto **emisión certificación SII** con evidencia y rollback, sin ampliar el núcleo fiscal R3.

## Alcance in

| Tema | Slice |
|------|-------|
| DEC-086 + plan + filas doc 10 | 249 ✅ |
| Índice operativo unificado | 250 ✅ |
| Plantilla evidencia R13 | 251 ✅ |
| Guía jornada supervisor | 252 ✅ |
| Ejecución piloto campo | 253 ✅ |
| Cierre documental | 254 ✅ |

## Fuera de alcance

- SII **producción** y folios productivos sin DEC nueva.
- Transbank live, fiado, ERP, omnicanal.
- Certificados, CAF o capturas con PII en repositorio.
- Kora emisor DTE obligatorio.
- Adaptador real correo/WhatsApp (DEC-085).

## DoD gate (SC-254-DOC)

- [x] DEC-086 en doc 16 (SLICE-249).
- [x] SLICE-250: índice R13 enlaza R10, R3, gate0, sii-cert.
- [x] SLICE-251: plantilla evidencia actualizada para post-R3.
- [x] SLICE-252: guía supervisor (cert, cola DTE, envío boleta, rollback).
- [x] SLICE-253: evidencia campo **CERRADO** (local; sin secretos en commit).
- [x] Filas 249–254 ✅ en doc 10.
- [x] Acceptance `slice_254_cierre_gate_r13.md`.
- [x] Este archivo y plan 38 en estado cerrado.

## Próximo programa sugerido

1. **SII producción** — programa R15 [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md) (DEC-089/090; no extender R13).  
2. Adaptador real **BoletaDeliveryPort** (post DEC-085) si negocio lo pide.  
3. Backlog marco [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md) — nuevo gate con filas doc 10.

## Referencias

- DEC-086: [`decisiones/DEC-086-piloto-sii-cert.md`](decisiones/DEC-086-piloto-sii-cert.md)
- Acceptance: `test/acceptance/slice_249_gate_piloto_sii.md` … `slice_254_cierre_gate_r13.md`