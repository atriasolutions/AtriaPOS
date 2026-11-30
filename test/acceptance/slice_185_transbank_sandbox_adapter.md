# SLICE-185 — Adapter Transbank sandbox

**RF:** RF-099 · **Prerrequisito:** SLICE-184.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-185-01 | `TransbankSandboxPaymentTerminalGateway` aprueba vía transporte fake | `transbank_sandbox_payment_terminal_gateway_test` |
| SC-185-02 | Idempotencia `storeId`+`saleDraftId` no duplica llamada transport | mismo |
| SC-185-03 | Rechazo transport → status `rechazado` | mismo |
| SC-185-04 | `HttpTransbankTerminalTransport` parsea JSON aprobado (MockClient) | mismo |

## Handoff SLICE-186

- Inyectar `createPaymentTerminalGateway()` en `PosComposition` cuando feature ON.
- UI cobro terminal en checkout; no eliminar débito/crédito manual.