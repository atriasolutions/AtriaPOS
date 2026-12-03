# SLICE-250 — Índice piloto cert R13

## SC-250-OPS-01

```gherkin
Dado programa R13 abierto
Entonces runbooks/r13-piloto-sii-cert-indice.md enlaza gate0, R3, sii-cert y evidencia
```

## SC-250-OPS-02

```gherkin
Dado tienda-piloto-indice y sii-piloto-indice
Entonces apuntan al índice R13 como ruta vigente
```

## Cierre

- [x] SC-250-OPS-01…02