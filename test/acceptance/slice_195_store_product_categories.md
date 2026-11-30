# SLICE-195 — Categorías internas por tienda

RF-100. Drift schema v30. Prerrequisito: SLICE-194.

## SC-195-01 — Dominio

```gherkin
Cuando creo categoría y producto con categoryId
Entonces búsqueda por categoría lista el SKU
```

## SC-195-02 — Validación

```gherkin
Cuando categoryId no existe
Entonces VALIDACION al crear producto
```

## SC-195-API-01/02 — ProductService

```gherkin
listStoreProductCategories / createStoreProductCategory
searchProducts con categoryId filtra resultados
```

## SC-195-UI-01 — POS

```gherkin
Alta con selector de categoría; chips en Vender filtran catálogo
```

Tests: `store_product_category_test`, `product_category_api_test`, `product_category_ui_e2e_test`.