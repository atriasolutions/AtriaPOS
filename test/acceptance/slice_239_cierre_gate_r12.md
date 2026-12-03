# SLICE-239 — Cierre gate R12

## SC-239-DOC-01

```gherkin
Dado slices 235–238 cerrados con tests verdes
Entonces filas 235–239 marcadas en doc 10
```

## SC-239-DOC-02

```gherkin
Dado DEC-077…080
Entonces PLU, margen, clientes factura y barcode PDF acotados al marco una tienda
```

## SC-239-DOC-03

```gherkin
Dado exclusiones del gate 35
Entonces e2e masivo, RF-052, SII live y loyalty siguen fuera
```

Evidencia: `docs/35-gate-r12.md`, `docs/35-esbozo-revision-r12.md`, DEC-077…080 en `docs/decisiones/`.

## Cierre

- [x] SC-239-DOC-01…03