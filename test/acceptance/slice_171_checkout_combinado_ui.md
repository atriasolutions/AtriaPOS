# SLICE-171 — UI pago combinado

**RF:** RF-031 · **DEC:** DEC-069 · **Prerrequisito:** SLICE-170.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-171-UI-01 | Boleta: efectivo parcial + débito por saldo | `combined_checkout_ui_e2e_test` |
| SC-171-UI-02 | Factura con receptor válido + combinado | idem |
| SC-171-UI-03 | Combinado solo efectivo con vuelto | idem |
| SC-171-UI-04 | Saldo pendiente sin tarjeta: Cobrar deshabilitado | idem |
| SC-171-UI-05 | Etiqueta `checkout_pending_clp_label` con saldo | idem |
| SC-171-UI-06 | Saldo con medio crédito | idem |

**Keys:** `checkout_mode_combined`, `checkout_combined_cash_field`, `checkout_pending_clp_label`, `checkout_card_debito`, `checkout_card_credito`, `confirm_checkout_button`.

## Handoff SLICE-172

Con 171 cerrado, siguiente entrega Ola 1: **movimientos de caja** (dominio `ShiftCashMovement`, Drift, API). Ver `docs/25-ola-1-caja-cobro.md` § 172 y `test/acceptance/slice_172_movimientos_caja.md`.