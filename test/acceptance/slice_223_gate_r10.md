# SLICE-223 — Gate R10 piloto tienda

## SC-223-DOC-01

```gherkin
Dado doc 32 plan y gate piloto R10
Entonces slices 223–228 definidos en doc 10
```

## SC-223-DOC-02

```gherkin
Dado DEC-074 piloto barrio
Entonces BLE no es obligatorio para CERRADO si companion HTML validado
```

## SC-223-DOC-03

```gherkin
Dado exclusiones en gate 32
Entonces SII live y Transbank live fuera de R10
```

## SC-223-DOC-04

```gherkin
Dado post-R9 en doc 29 o plan 32
Entonces siguiente programa operativo es R10 piloto tienda
```

Evidencia: `docs/32-plan-revision-piloto-r10.md`, `docs/32-gate-piloto-tienda-r10.md`, `DEC-074-piloto-barrio-r10.md`.