# SLICE-174 — Cierre: totales por medio (core)

**RF:** RF-041 · **Prerrequisito:** SLICE-172/173.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-174-01 | Venta combinada: mapa por medio | `close_shift_test` |
| SC-174-02 | Venta anulada no suma en totales | idem |
| SC-174-03 | API `closeShift` devuelve `paymentTotalsClp` | `shift_service_test` |

**Dominio:** `shiftPaymentTotalsClp` en [`shift_payment_totals.dart`](packages/core/lib/domain/shift_payment_totals.dart).

## Handoff SLICE-175

Mostrar `paymentTotalsClp` en [`close_shift_screen.dart`](apps/pos_app/lib/screens/close_shift_screen.dart) (`close_shift_payment_totals`). e2e según [`slice_175_cierre_ola1.md`](test/acceptance/slice_175_cierre_ola1.md). Sin reabrir 174.