# 38 — Gate piloto SII certificación (R13)

**Estado:** **Abierto** (249 ✅ doc; 250–254 pendientes).  
**Prerrequisito:** R3 ✅; R10 ✅; DEC-086 (SLICE-249).  
**Plan madre:** [`38-plan-piloto-sii-cert.md`](38-plan-piloto-sii-cert.md).

## Objetivo

Cerrar el piloto **emisión certificación SII** con evidencia y rollback, sin ampliar el núcleo fiscal R3.

## Alcance in

| Tema | Slice |
|------|-------|
| DEC-086 + plan + filas doc 10 | 249 ✅ |
| Índice operativo unificado | 250 |
| Plantilla evidencia R13 | 251 |
| Guía jornada supervisor | 252 |
| Ejecución piloto campo | 253 |
| Cierre documental | 254 |

## Fuera de alcance

- SII **producción** y folios productivos sin DEC nueva.
- Transbank live, fiado, ERP, omnicanal.
- Certificados, CAF o capturas con PII en repositorio.
- Kora emisor DTE obligatorio.
- Adaptador real correo/WhatsApp (DEC-085).

## DoD gate (SC-254-DOC)

- [x] DEC-086 en doc 16 (SLICE-249).
- [ ] SLICE-250: índice R13 enlaza R10, R3, gate0, sii-cert.
- [ ] SLICE-251: plantilla evidencia actualizada para post-R3.
- [ ] SLICE-252: guía supervisor (cert, cola DTE, envío boleta, rollback).
- [ ] SLICE-253: evidencia campo **CERRADO** (local; sin secretos en commit).
- [ ] Filas 249–254 ✅ en doc 10.
- [ ] Acceptance `slice_254_cierre_gate_r13.md`.

## Prerrequisitos operador

1. [`scripts/ci-local.ps1`](../scripts/ci-local.ps1) verde en rama de trabajo.
2. [`docs/gate0-slice8b-piloto.md`](gate0-slice8b-piloto.md) completado.
3. [`38-plan-piloto-sii-cert.md`](38-plan-piloto-sii-cert.md) leído.

## Referencias

- DEC-086: [`decisiones/DEC-086-piloto-sii-cert.md`](decisiones/DEC-086-piloto-sii-cert.md)
- Acceptance apertura: `test/acceptance/slice_249_gate_piloto_sii.md`