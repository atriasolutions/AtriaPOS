# SLICE-204 — PrintSaleReceipt (core)

## SC-204-01

```gherkin
Dado venta en repositorio
Cuando PrintSaleReceipt con impresora fake
Entonces el documento incluye sale_id y líneas
```

Tests: `print_sale_receipt_test.dart`.