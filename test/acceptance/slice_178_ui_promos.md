# SLICE-178 — UI promociones en Vender

**RF:** RF-033 · **Prerrequisito:** SLICE-177.

| SC | Comportamiento | Test |
|----|----------------|------|
| SC-178-API-01 | `SaleService.applyPromotion` actualiza total | `sale_service_test` |
| SC-178-UI-01 | Supervisor aplica 10 %, cobra total post-descuento | `promotion_ui_e2e_test` |
| SC-178-UI-02 | Cajero no ve botón promo | `promotion_ui_e2e_test` |

**Keys:** `cart_line_promo_*`, `cart_line_promo_dialog`, `promo_percent_chip_*`, `cart_line_discount_*`.

## Handoff SLICE-179

Export CSV ventas (`ExportSalesCsv`, API-013).