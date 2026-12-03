# SLICE-264 — Plantilla evidencia R15

## SC-264-OPS-01

```gherkin
Dado r15-piloto-campo-evidencia.md
Entonces incluye checklist prod sin campos de secreto en repo
Y estado PREPARADO hasta SLICE-266
```

## SC-264-OPS-02

```gherkin
Dado evidencia R13 CERRADO en repo documental
Entonces ciclo R15 referencia R13 sin duplicar folios cert
```

## Cierre

- [x] SC-264-OPS-01…02