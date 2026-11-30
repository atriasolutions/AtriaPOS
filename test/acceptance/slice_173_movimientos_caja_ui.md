# SLICE-173 — UI movimientos de caja

**RF:** RF-042 · **DEC:** DEC-070 · **Prerrequisito:** SLICE-172.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-173-UI-01 | Registra ingreso | `shift_cash_movement_ui_e2e_test` |
| SC-173-UI-02 | Registra retiro válido | idem |
| SC-173-UI-03 | Retiro excesivo → mensaje error | idem |
| SC-173-UI-04 | Opciones → Movimientos de caja | idem |
| SC-173-UI-05 | Cajero no ve ítem menú | `close_shift_ui_e2e_test` SC-041-UI-02 |

**Keys:** `operation_menu_shift_cash`, `shift_cash_amount_field`, `shift_cash_note_field`, `shift_cash_submit_button`, `shift_cash_movement_list`.

## Handoff SLICE-174

Reintroducir totales por medio en cierre (`paymentTotalsClp`, `shift_payment_totals.dart`, diálogo `close_shift_payment_totals`). Tests SC-174 en core y UI. Sin reabrir slice 173.