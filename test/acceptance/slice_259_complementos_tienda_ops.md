# SLICE-259 — Runbook complementos tienda

## SC-259-OPS-01

```gherkin
Dado adaptadores R14 en adapters
Entonces existe runbook r14-activacion-complementos-tienda con checklist
```

## SC-259-OPS-02

```gherkin
Dado índice r14-complementos-tienda-indice
Entonces enlaza boleta, sale-emitted y activación sin secretos en repo
```

## SC-259-OPS-03

```gherkin
Dado rollback documentado
Entonces operador puede volver a noop sin cambiar código
```

Evidencia: `runbooks/r14-activacion-complementos-tienda.md`, `runbooks/r14-complementos-tienda-indice.md`.

## Cierre

- [x] SC-259-OPS-01…03