# SLICE-229 — Gate R11 paridad caja/inventario

## SC-229-DOC-01

```gherkin
Dado plan R11 autorizado
Entonces slices 229–233 definidos en doc 10
```

## SC-229-DOC-02

```gherkin
Dado DEC-075
Entonces hold no es cotización, reposición no es OC, y void+lote es corrección RF-032/085
```

## SC-229-DOC-03

```gherkin
Dado exclusiones en gate 34
Entonces SII live, Transbank live, fiado y cotización quedan fuera de R11
```

## SC-229-DOC-04

```gherkin
Dado R10 cerrado
Entonces el programa operativo activo es R11 (doc 34), no código de hold/void-lote/reposición en este slice
```

Evidencia: `docs/34-esbozo-revision-r11.md`, `docs/34-gate-r11.md`, `docs/decisiones/DEC-075-r11-caja-inventario.md`.
