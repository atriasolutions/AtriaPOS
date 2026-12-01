# SLICE-205 — Ticket post-cobro (UI)

## SC-205-UI-01

```gherkin
Dado receiptPrintEnabled y venta cobrada
Entonces imprime y muestra botón Reimprimir en diálogo
```

## SC-205-UI-02

```gherkin
Dado fallo de impresora
Entonces snackbar de error y venta permanece registrada
```

Tests: integración manual + wiring `sale_screen.dart`.