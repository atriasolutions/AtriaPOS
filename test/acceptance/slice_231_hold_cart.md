# SLICE-231 — Hold de carrito (RF-030 ext., DEC-075)

| ID | Criterio |
|----|----------|
| SC-231-01 | Hold con etiqueta, listar y retomar al carro abierto |
| SC-231-02 | Cuarto hold en el mismo turno → `CONFLICTO` |
| SC-231-03 | Carro vacío no se deja en espera |
| SC-231-04 | Cerrar turno descarta held (no se retoma) |
| SC-231-05 | Carro `held` no admite líneas |
| SC-231-API-01 | `holdCart` / `listHeldCarts` / `resumeHeldCart` |
| SC-231-UI-01 | Vender: En espera y Retomar |

## Automatizado

`packages/core/test/application/hold_cart_test.dart`  
`packages/core/test/api/sale_service_test.dart`  
`apps/pos_app/test/hold_cart_ui_e2e_test.dart`
