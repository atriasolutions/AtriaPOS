# DEC-091 — Higiene post-R15 y umbral cobertura core

**Estado:** ✅ Aceptada (SLICE-268)  
**Fecha:** 2026-12-07  
**Contexto:** Programas R3–R15 cerrados; cola doc 33 sin fila 268; recomendación SLICE-36 (`docs/18`) de gate ≥ 80 % en `packages/core` no activada.

## Decisión

1. **SLICE-268** es higiene/calidad: alinear backlog e índices con R15 cerrado; **no** abre Transbank live ni SMTP/WA nativo.
2. **Umbral RNF-030:** `scripts/coverage-core.ps1` mide líneas de `packages/core/lib` y **falla** si cobertura &lt; 80 %.
3. **CI local:** `scripts/ci-local.ps1` ejecuta ese script en lugar de `dart test` suelto en core (una pasada con cobertura).
4. **GitHub Actions:** el job `core` usa el mismo script (paridad con ci-local).
5. Artefacto `coverage/` sigue fuera de git (`.gitignore`).
6. SII producción queda **dentro** del marco operativo (runbooks R15); **Transbank live** sigue programa aparte.

## Consecuencias

- Sin RF de producto ni cambios de contrato API.
- BLE SLICE-50 permanece ABIERTO (hardware).
- Siguiente programa de producto: DEC + gate (p. ej. Transbank live o SMTP nativo).

## Referencias

- RNF-030 / doc 09; diagnóstico [`18-diagnostico-pruebas.md`](../18-diagnostico-pruebas.md)  
- Backlog: [`33-backlog-marco-nucleo.md`](../33-backlog-marco-nucleo.md)  
