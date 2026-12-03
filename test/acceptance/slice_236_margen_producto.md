# SLICE-236 — Margen por producto

RF-061. Gate R12 (abierto).

## SC-236-01 — Cálculo margen

```gherkin
Dado precio venta 1000 y costo 600
Cuando calcula margen
Entonces marginClp 400 y marginPercent 40
```

## SC-236-02 — Sin costo

```gherkin
Dado producto sin costClp
Entonces listado margen muestra "sin dato" en margen
```

## SC-236-03 — Listado supervisor

```gherkin
Dado supervisor autenticado
Cuando abre Margen por producto
Entonces ve venta, costo y margen por SKU
```

## SC-236-04 — Costo en alta y ficha

```gherkin
Dado supervisor
Cuando ingresa costo opcional al crear o en ficha producto
Entonces persiste y aparece en reporte
```

## SC-236-05 — Cajero

```gherkin
Dado cajero
Cuando lista productos o margen
Entonces no autorizado en margen; costo oculto en listado stock
```

Tests: `product_margin_test.dart`, `list_product_margins_test.dart`, `set_product_cost_test.dart`, `product_margins_api_test.dart`, UI `product_margins_ui_e2e_test.dart`.

## Cierre

- [x] SC-236-01…05