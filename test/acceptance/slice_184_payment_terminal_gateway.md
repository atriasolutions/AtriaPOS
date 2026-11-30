# SLICE-184 — Puerto terminal de pago (core)

**RF:** RF-099 · **Prerrequisito:** SLICE-183 (gate API-015).

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-184-01 | Fake gateway aprueba y devuelve voucher; idempotencia `storeId`+`saleDraftId` | `payment_terminal_gateway_test` |
| SC-184-02 | Cargo rechazado → fallo `PAGO_RECHAZADO` (no checkout) | `payment_terminal_gateway_test`, `charge_payment_terminal_test` |
| SC-184-03 | Feature `transbankIntegration` OFF → `PROHIBIDO` | `charge_payment_terminal_test` |
| SC-184-API-01 | `PaymentTerminalService.chargeTerminal` aprueba | `payment_terminal_api_test` |
| SC-184-API-02 | Rechazo → HTTP 402 | `payment_terminal_api_test` |

## Handoff SLICE-185

- Adapter Transbank sandbox implementando `PaymentTerminalGateway` (sin tocar `ChargePaymentTerminal`).
- Mantener fake para tests de regresión; SC-185-01 con HTTP mockeado.