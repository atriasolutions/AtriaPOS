# SLICE-256 — Gate R14 complementos (apertura)

## SC-256-DOC-01

```gherkin
Dado prep R14 cerrado
Entonces slices 255–260 definidos en doc 10 y plan 39-plan-complementos-r14
```

## SC-256-DOC-02

```gherkin
Dado DEC-088
Entonces adaptadores en packages/adapters con modos noop, file y http
Y SaleEmitted HTTP opcional sin bloquear venta
```

## SC-256-DOC-03

```gherkin
Dado exclusiones gate 39
Entonces Kora emisor DTE y credenciales en repo quedan fuera
```

## SC-256-DOC-04

```gherkin
Dado SLICE-256
Entonces no hay código adaptador 257+ en el commit
```

Evidencia: `docs/39-plan-complementos-r14.md`, `docs/39-gate-r14.md`, `docs/decisiones/DEC-088-r14-complementos-frontera.md`, `docs/39-gate-r14-prep.md`.

## Cierre

- [x] SC-256-DOC-01…04