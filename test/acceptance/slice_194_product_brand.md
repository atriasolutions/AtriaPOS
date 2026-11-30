# SLICE-194 — Marca en SKU y búsqueda

RF-010, RF-100. Drift schema v29 (`products.brand`).

## SC-194-01 — Create persiste marca

```gherkin
Cuando creo producto con brand opcional
Entonces queda almacenado en dominio y repositorio
```

## SC-194-02 — Search por marca

```gherkin
Dado producto con marca "Kola Champeón"
Cuando busco "champe"
Entonces aparece en resultados
```

## SC-194-API-01 — API expone marca

```gherkin
POST/GET search incluyen brand en response items
```

## SC-194-UI-01 — Alta y búsqueda

```gherkin
Campo Marca en ProductCreateScreen
Búsqueda in-process encuentra por marca
```

Tests: `create_product_test`, `search_products_test`, `product_service_test`, `product_create_ui_e2e_test`.