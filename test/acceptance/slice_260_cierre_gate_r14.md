# SLICE-260 — Cierre gate R14 complementos

## SC-260-DOC-01

```gherkin
Dado slices 255–259 cerrados con tests verdes
Entonces filas 255–260 marcadas en doc 10
```

## SC-260-DOC-02

```gherkin
Dado DEC-087 y DEC-088
Entonces adaptadores file/http y webhook quedan opcionales sin Kora DTE
```

## SC-260-DOC-03

```gherkin
Dado exclusiones gate 39
Entonces SMTP en núcleo y secretos en repo siguen fuera
```

Evidencia: `docs/39-gate-r14.md`, `docs/39-plan-complementos-r14.md`, `runbooks/r14-complementos-tienda-indice.md`, tests `boleta_delivery_factory_test.dart`, `sale_emitted_complement_factory_test.dart`.

## Cierre

- [x] SC-260-DOC-01…03