# SLICE-262 — Gate R15 SII producción (apertura)

## SC-262-DOC-01

```gherkin
Dado prep R15 cerrado
Entonces slices 262–267 definidos en doc 10 y plan 40-plan-sii-produccion
Y gate 40-gate-r15-sii-produccion en estado abierto
```

## SC-262-DOC-02

```gherkin
Dado DEC-090
Entonces SII_AMBIENTE=prod requiere R13 CERRADO y Gate 0
Y CI permanece sin ambiente prod
```

## SC-262-DOC-03

```gherkin
Dado exclusiones gate 40
Entonces Kora emisor DTE, Transbank live y secretos en repo quedan fuera
```

## SC-262-DOC-04

```gherkin
Dado SLICE-262
Entonces no hay código producto 263+ ni SII_AMBIENTE=prod en el commit
```

Evidencia: `docs/40-plan-sii-produccion.md`, `docs/40-gate-r15-sii-produccion.md`, `docs/decisiones/DEC-090-r15-sii-produccion-frontera.md`, `docs/40-gate-r15-prep.md`.

## Cierre

- [x] SC-262-DOC-01…04