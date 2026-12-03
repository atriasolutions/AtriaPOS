# SLICE-246 — Complemento venta emitida (stub)

## SC-246-01

```gherkin
Dado checkout con DTE EMITIDA
Entonces SaleEmittedComplementPort recibe evento con saleId y folio
```

## SC-246-02

```gherkin
Dado complemento que falla
Entonces la venta sigue EMITIDA (R-K4)
```

Tag tests: `complement` en `sale_emitted_complement_test.dart`.

## Cierre

- [x] SC-246-01
- [x] SC-246-02