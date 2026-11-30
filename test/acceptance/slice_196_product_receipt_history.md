# SLICE-196 — Últimas recepciones en ficha producto

RF-085 / RF-100. Solo lectura. Prerrequisito: ingreso con guía/lote (SLICE-85+).

## SC-196-01 — Dominio

```gherkin
Cuando existen movimientos RECEPCION con delta positivo
Entonces listProductReceiptHistory devuelve los más recientes (límite 5) con guía, lote y vencimiento
```

## SC-196-02 — Producto inexistente

```gherkin
Cuando el productId no existe
Entonces NO_ENCONTRADO
```

## SC-196-API-01 — InventoryService

```gherkin
Tras recordStockReceipt, listProductReceiptHistory expone guía y lote del ingreso
```

## SC-196-UI-01 — POS

```gherkin
Desde consulta stock, ficha producto muestra sección «Últimas recepciones» con datos del ingreso
```

Tests: `list_product_receipt_history_test`, `product_receipt_history_api_test`, `product_receipt_history_ui_e2e_test`.