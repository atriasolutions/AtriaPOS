# SLICE-269 — Higiene companion_web legacy

## SC-269-TEST-01

```gherkin
Dado apps/companion_web
Cuando flutter test
Entonces todos los tests pasan
```

## SC-269-HIG-01

```gherkin
Dado companion_client y tests companion
Entonces no hay imports muertos de application/domain en el slice
```

## SC-269-DOC-01

```gherkin
Dado doc 07 contratos companion
Entonces companion_html sigue siendo cliente canónico y companion_web es legacy PWA
```

Evidencia: `apps/companion_web/lib/main.dart`, `docs/07-contratos-api-publica.md`.

## Cierre

- [x] SC-269-TEST-01…DOC-01