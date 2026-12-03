# SLICE-240 — e2e `pos_app` y CI local (A-2)

## SC-240-TEST-01

```gherkin
Dado suite flutter test en apps/pos_app
Entonces todos los tests pasan (etiquetas español Chile, menú Opciones cajero)
```

## SC-240-CI-01

```gherkin
Dado scripts/ci-local.ps1
Entonces check-openapi incluye rutas margen SLICE-236 y el pipeline completa sin error
```

Evidencia: `apps/pos_app/test/cajero_options_assertions.dart`, ajustes e2e 2026-12-03.

## Cierre

- [x] SC-240-TEST-01
- [x] SC-240-CI-01