# SLICE-245 — Activación cert en tienda (ops)

## SC-245-OPS-01

```gherkin
Dado tienda post-R10 en DTE fake
Entonces existe runbook r3-activacion-cert-tienda con checklist y rollback
```

## SC-245-OPS-02

```gherkin
Dado el runbook
Entonces no exige secretos en repositorio
Y enlaza gate0, sii-cert y evidencia piloto
```

## Cierre

- [x] SC-245-OPS-01
- [x] SC-245-OPS-02