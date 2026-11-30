# DEC-072 — Terminal Transbank en R6 Ola 3

- **Estado:** Aceptado
- **Fecha:** 2026-11-30
- **Prioridad:** P1
- **Relacionado:** RF-099, SLICE-183–186, DEC-029 (diseño port)

## Contexto

R5 entregó flag `transbankEnabled` y stub. Ola 3 conecta terminal real sin eliminar cobro manual débito/crédito.

## Decisión

1. Puerto `PaymentTerminalGateway` en core (async), implementación sandbox primero.
2. **Feature efectiva:** `transbankIntegration` del perfil tienda; si OFF, UI sin cambios respecto a post-Ola-1.
3. **Flujo:** cargo terminal → al aprobar, confirmar venta con pago tarjeta (monto autorizado).
4. **Conciliación v1:** manual; registrar `voucherRef` en auditoría categoría PAGOS.
5. **Idempotencia:** clave `saleDraftId` / `cartId` en solicitud de cargo.
6. Hardware piloto documentado en runbook; CI usa fake gateway.

## Consecuencias

- Cierra deuda DEC-029 con implementación concreta en Ola 3.
- No sustituye pago combinado manual.

## Actualización de docs

- [x] docs/25-ola-3
- [x] runbooks/transbank-piloto-sandbox.md
- [x] docs/07 API-015 (borrador, SLICE-183)
- [x] test/acceptance/slice_183_gate_ola3.md