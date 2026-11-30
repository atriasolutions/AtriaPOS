# SLICE-183 — Gate Ola 3 R6 (Transbank + presets)

**Prerrequisito:** Ola 2 en código (SLICE-177–182). **Sin** código de producto en slices 184–188.

| SC | Comportamiento |
|----|----------------|
| SC-183-DOC-01 | DEC-072 y [`docs/25-ola-3-integraciones.md`](../../docs/25-ola-3-integraciones.md) en repo; runbook sandbox con checklist hardware |
| SC-183-DOC-02 | Borrador **API-015** `PaymentTerminalGateway` en doc 07 (async, idempotencia `saleDraftId`, fallback manual) |
| SC-183-DOC-03 | Presets rubro SLICE-187: tabla doc 24 / ola-3; `PATCH` bundle sin nuevo `posTemplateId` |
| SC-183-DOC-04 | Ola 2 cierre técnico en maestro R6; separación `transbankIntegration` ≠ `cardPaymentCheckout` |
| SC-183-DOC-05 | Fila 183 ✅ doc 10; SC-183 en doc 12b; CHANGELOG; DEC-029 alineado DEC-072 |
| SC-183-DOC-06 | Handoff SLICE-184: tests fake gateway antes de adapter sandbox |

## SC-183-DOC-01

Runbook [`runbooks/transbank-piloto-sandbox.md`](../../runbooks/transbank-piloto-sandbox.md) con pasos piloto y evidencia sin secretos.

## SC-183-DOC-02

Secuencia checkout terminal en ola-3; auditoría PAGOS con `voucherRef` (RF-070 amend en implementación 184+).

## SC-183-DOC-04

Maestro [`docs/25-plan-revision-operacion-comercial.md`](../../docs/25-plan-revision-operacion-comercial.md): Ola 2 ✅ en `main`.

## Handoff SLICE-184

- Puerto `PaymentTerminalGateway` en `packages/core`.
- Fake en tests (`SC-184-01` aprobado, `SC-184-02` rechazado sin venta).
- No tocar flujo manual combinado (DEC-069).

**Estado gate:** ✅ Cerrado en documentación 2026-11-30 (pre-código Ola 3).