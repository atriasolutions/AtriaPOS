# SLICE-268 — Higiene post-R15 y cobertura core

## SC-268-DOC-01

```gherkin
Dado R15 cerrado y DEC-091
Entonces doc 33 distingue SII prod (runbooks) de Transbank live (fuera)
Y fila 268 está en doc 10
```

## SC-268-DOC-02

```gherkin
Dado exclusiones DEC-091
Entonces Transbank live y SMTP nativo no se implementan en este slice
```

## SC-268-COV-01

```gherkin
Dado scripts/coverage-core.ps1
Cuando la cobertura de lineas de packages/core/lib es menor a 80%
Entonces el script falla
```

## SC-268-COV-02

```gherkin
Dado ci-local.ps1
Entonces el paso core usa coverage-core.ps1 (umbral RNF-030)
```

Evidencia: `docs/decisiones/DEC-091-higiene-post-r15-cobertura.md`, `scripts/coverage-core.ps1`, `docs/33-backlog-marco-nucleo.md`.

## Cierre

- [x] SC-268-DOC-01…02
- [x] SC-268-COV-01…02
