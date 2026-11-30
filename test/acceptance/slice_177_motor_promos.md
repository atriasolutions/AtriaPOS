# SLICE-177 — Motor promociones (core)

**RF:** RF-033 · **Prerrequisito:** SLICE-176.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-177-01 | Descuento % 1–50 sobre subtotal línea | `apply_promotions_test` |
| SC-177-02 | Pack N×M mismo SKU (ej. 2×1) | `apply_promotions_test` |
| SC-177-03 | % fuera de rango → VALIDACION | `apply_promotions_test` |
| SC-177-04 | Cajero no aplica promo | `apply_promotions_test` |
| SC-177-05 | Checkout total y `SaleLine` post-descuento | `promotion_checkout_test` |

**API:** `ApplyPromotions` (in-process); endpoint HTTP en SLICE-178.

## Handoff SLICE-178

UI en **Vender** para supervisor/dueño: selector % línea o pack; cablear `ApplyPromotions` vía `SaleService`.