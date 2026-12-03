# SLICE-267 — Cierre gate R15 SII producción

## SC-267-DOC-01

```gherkin
Dado slices 261–266 cerrados
Entonces filas 261–267 marcadas en doc 10
```

## SC-267-DOC-02

```gherkin
Dado DEC-089 y DEC-090
Entonces runbooks prod, evidencia y rollback quedan acotados sin prod en CI
```

## SC-267-DOC-03

```gherkin
Dado exclusiones gate 40
Entonces certificados en repo y SMTP nativo en núcleo siguen fuera
```

Evidencia: `docs/40-gate-r15-sii-produccion.md`, `docs/40-plan-sii-produccion.md`, `runbooks/r15-sii-produccion-indice.md`, `runbooks/r15-piloto-campo-evidencia.md`.

## Cierre

- [x] SC-267-DOC-01…03