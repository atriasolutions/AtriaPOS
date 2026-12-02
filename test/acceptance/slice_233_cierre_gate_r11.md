# SLICE-233 — Cierre gate R11

## SC-233-DOC-01

```gherkin
Dado slices 229–232 cerrados
Entonces filas 229–233 marcadas en doc 10
```

## SC-233-DOC-02

```gherkin
Dado DEC-075
Entonces hold no es cotización, reposición no es OC, void+lote restaura FEFO
```

## SC-233-DOC-03

```gherkin
Dado exclusiones del gate 34
Entonces SII live, Transbank live, fiado y cotización siguen fuera
```

Evidencia: `docs/34-gate-r11.md`, `docs/34-esbozo-revision-r11.md`, `docs/decisiones/DEC-075-r11-caja-inventario.md`.
