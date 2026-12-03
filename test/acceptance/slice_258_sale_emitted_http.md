# SLICE-258 — SaleEmitted complement HTTP

## SC-258-01

```gherkin
Dado SALE_EMITTED_COMPLEMENT=http
Entonces el adaptador POSTea JSON con saleId y folio
```

## SC-258-02

```gherkin
Dado webhook responde error
Entonces emitSaleDte deja la venta EMITIDA (R-K4)
```

## SC-258-03

```gherkin
Dado PosComposition
Entonces SaleService y DteService comparten createSaleEmittedComplementPort
```

Tag tests: `sale_emitted_complement_factory_test.dart`, `complement`.

## Cierre

- [x] SC-258-01…03