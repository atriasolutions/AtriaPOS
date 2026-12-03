# SLICE-261 — Gate prep R15 SII producción

## SC-261-DOC-01

```gherkin
Dado R3, R13 y R14 cerrados
Entonces slices 261–267 definidos en doc 10 y plan 40-plan-sii-produccion
```

## SC-261-DOC-02

```gherkin
Dado DEC-089
Entonces producción SII requiere cert CERRADO y Gate 0 antes de folios prod
Y CI sigue sin ambiente prod
```

## SC-261-DOC-03

```gherkin
Dado SLICE-261
Entonces no hay código producto 262+ ni SII_AMBIENTE=prod en el commit
```

Evidencia: `docs/40-gate-r15-prep.md`, `docs/decisiones/DEC-089-gate-prep-r15-sii-produccion.md`.

## Cierre

- [x] SC-261-DOC-01…03