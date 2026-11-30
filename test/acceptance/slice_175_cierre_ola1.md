# SLICE-175 — Cierre Ola 1 UI

**RF:** RF-041 · **Prerrequisito:** SLICE-174 (core), SLICE-171 (dialog pagos).

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-175-UI-01 | Diálogo cierre muestra medios de pago | `close_shift_ui_e2e_test` |
| SC-175-UI-02 | Post-venta combinada lista pagos | `combined_checkout_ui_e2e_test` SC-171-UI-01 |

**Keys:** `close_shift_payment_totals`, `checkout_result_payments`.

## Handoff SLICE-176

Gate e inicio **Ola 2** backoffice: [`slice_176_gate_ola2.md`](test/acceptance/slice_176_gate_ola2.md), [`docs/25-ola-2-backoffice.md`](docs/25-ola-2-backoffice.md). Ola 1 (170–175) cerrada en app + core.