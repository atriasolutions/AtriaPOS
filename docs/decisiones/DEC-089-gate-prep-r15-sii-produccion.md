# DEC-089 — Gate preparación R15 (SII producción)

**Estado:** ✅ Aceptada (SLICE-261)  
**Fecha:** 2026-12-03  
**Contexto:** R3, R13 cert y R14 cerrados; C-3 doc 33 pendiente fase **producción** con DEC nueva.

## Decisión

1. **R15** es programa **documental y operativo** para ambiente **producción SII**; no reabre R3 ni R13 en caliente.
2. **Prerrequisito tienda:** piloto cert R13 **CERRADO** + Gate 0 cliente antes de `SII_AMBIENTE=prod` y CAF producción.
3. **Núcleo:** mismo `DteGateway` y cola DEC-082/DEC-083; **sin** Kora emisor obligatorio; complementos R14 opcionales.
4. **Secretos:** `.pfx`, CAF prod, claves y evidencia con PII **fuera** del repo y del chat.
5. **CI:** permanece `fake` / `replay`; prod solo en define de tienda documentado en runbook.
6. Slices de implementación **262+** solo tras plan/gate R15 (SLICE-262, DEC-090).

## Consecuencias

- SLICE-261 solo documentación, DEC y filas doc 10; sin código fiscal ni prod en commit.
- RF-052 sigue vía adaptadores R14; SMTP/WA nativo núcleo sigue fuera.

## Referencias

- DEC-082, DEC-086, DEC-088  
- Prep: [`40-gate-r15-prep.md`](../40-gate-r15-prep.md)  
- Plan: [`40-plan-sii-produccion.md`](../40-plan-sii-produccion.md)