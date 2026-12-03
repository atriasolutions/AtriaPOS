# SLICE-237 — Clientes habituales en factura

RF-097 ext. Gate R12 (abierto).

## SC-237-01 — Listado por tienda

```gherkin
Dado receptores guardados en dos tiendas
Cuando lista clientes de factura
Entonces solo los de la tienda activa, orden por razón social
```

## SC-237-02 — API cobro

```gherkin
Dado cajero autenticado
Cuando listInvoiceCustomers
Entonces ítems con los 8 campos del receptor
```

## SC-237-03 — UI dropdown

```gherkin
Dado al menos un cliente guardado
Cuando elige Factura en cobro
Entonces aparece lista y al elegir cliente completa el formulario
```

## SC-237-04 — Sin admin

```gherkin
Cuando busca pantalla de alta de clientes
Entonces no existe; altas solo vía factura exitosa
```

Tests: `list_invoice_customers_test.dart`, `invoice_customers_api_test.dart`, `invoice_customer_list_ui_e2e_test.dart`.

## Cierre

- [x] SC-237-01…04