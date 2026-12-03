# SLICE-235 — PLU corto interno

RF-010/011 ext. Gate R12 (abierto).

## SC-235-01 — Alta con PLU

```gherkin
Dado supervisor en alta de producto
Cuando ingresa PLU opcional válido y guarda
Entonces el producto persiste con PLU normalizado en mayúsculas
```

## SC-235-02 — Unicidad

```gherkin
Dado un PLU ya usado en la tienda
Cuando crea otro producto con el mismo PLU (sin importar mayúsculas)
Entonces CONFLICTO
```

## SC-235-03 — Búsqueda Vender

```gherkin
Dado producto con PLU ARZ-1
Cuando busca "arz-1" en Vender
Entonces aparece ese producto
```

## SC-235-04 — Validación

```gherkin
Cuando PLU tiene espacios o caracteres inválidos
Entonces VALIDACION
```

Tests: `product_short_plu_test.dart`, `drift_product_repository_test.dart` SC-235-05; UI campo `product_create_short_plu_field`.

## Cierre

- [x] SC-235-01…04