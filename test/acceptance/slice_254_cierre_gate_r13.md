# SLICE-254 — Cierre gate R13 piloto SII cert

## SC-254-DOC-01

```gherkin
Dado slices 249–253 cerrados
Entonces filas 249–254 marcadas en doc 10
```

## SC-254-DOC-02

```gherkin
Dado DEC-086
Entonces piloto cert, evidencia y rollback quedan acotados sin producción SII
```

## SC-254-DOC-03

```gherkin
Dado exclusiones gate 38
Entonces certificados en repo y adaptador SMTP real siguen fuera
```

Evidencia: `docs/38-gate-piloto-sii-cert.md`, `docs/38-plan-piloto-sii-cert.md`, `runbooks/r13-piloto-campo-evidencia.md`.

## Cierre

- [x] SC-254-DOC-01…03