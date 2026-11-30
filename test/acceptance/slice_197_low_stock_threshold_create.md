# SLICE-197 — Umbral stock bajo en alta producto

RF-022. Complementa alertas SLICE-181. Prerrequisito: dominio `Product.lowStockThreshold`.

## SC-197-01 — Dominio

```gherkin
Cuando creo producto con lowStockThreshold
Entonces persiste y aplica en LowStockPolicy
```

## SC-197-API-01 — ProductService

```gherkin
createProduct con lowStockThreshold
Entonces listLowStockAlerts expone umbral efectivo del SKU
```

## SC-197-UI-01 — POS

```gherkin
En alta producto, campo umbral opcional
Entonces al guardar, alertas usan el valor indicado
```

Tests: `create_product_test`, `product_service_test`, `product_create_ui_e2e_test`.