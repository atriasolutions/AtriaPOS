# SLICE-172 — Movimientos de caja core

**RF:** RF-042 · **DEC:** DEC-070 · **Prerrequisito:** SLICE-171.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-172-01 | Ingreso persiste y lista | `shift_cash_movement_test` |
| SC-172-02 | Retiro excesivo → `VALIDACION` | idem |
| SC-172-03 | Turno cerrado → `VALIDACION` | idem |
| SC-172-04 | Cajero API → 403 | `shift_cash_movement_auth_test` |
| SC-172-05 | Ingreso aumenta efectivo esperado al cierre | `close_shift_test` |
| SC-172-06 | API lista movimientos tras registros | `shift_cash_movement_auth_test` |
| SC-172-07 | Neto ingreso/retiro en math | `shift_cash_math_test` |
| SC-172-DRIFT | Persistencia Drift | `drift_shift_test` |

**API:** API-012 `recordCashMovement` / `listCashMovements` en `ShiftService`.

## Handoff SLICE-173

UI de registro/listado en mostrador (`shift_cash_movement_screen`, menú operación). Ver `test/acceptance/slice_173_movimientos_caja_ui.md` y `docs/25-ola-1-caja-cobro.md` § 173. Prerrequisito: este slice en `main`.

**Nota:** Cierre con `paymentTotalsClp` → SLICE-174 (no incluido en 172).