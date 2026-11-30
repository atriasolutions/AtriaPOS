# SLICE-186 — UI cobro con terminal

**RF:** RF-099 · **Prerrequisito:** SLICE-185.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-186-UI-01 | Sin `transbankIntegration` efectivo, no aparece botón Terminal | `terminal_checkout_ui_e2e_test` |
| SC-186-UI-02 | Flag ON: cargo terminal → checkout → voucher en diálogo | `terminal_checkout_ui_e2e_test` |
| SC-186-UI-03 | Rechazo terminal: snackbar error, sin venta | `terminal_checkout_ui_e2e_test` |

## Implementación

- `PosComposition.paymentTerminalService` (`createPaymentTerminalGateway`).
- `CheckoutPanel`: botón Terminal, hint débito/crédito, combinado «Saldo con terminal».
- Flujo: `chargeTerminal` con `cartId` como `saleDraftId`, luego `SaleService.checkout`.

## Handoff SLICE-187

- Presets rubro en core/docs; sin cambios de UI terminal.