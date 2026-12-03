# SLICE-263 — Índice runbooks producción R15

## SC-263-OPS-01

```gherkin
Dado programa R15 abierto
Entonces runbooks/r15-sii-produccion-indice.md enlaza gate0, R13, R3 y DEC-090
```

## SC-263-OPS-02

```gherkin
Dado r13-piloto-sii-cert-indice y sii-piloto-indice
Entonces referencian el índice R15 como ruta de producción posterior
```

## Cierre

- [x] SC-263-OPS-01…02