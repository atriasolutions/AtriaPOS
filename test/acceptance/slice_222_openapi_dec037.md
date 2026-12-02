# SLICE-222 — OpenAPI DEC-037

## SC-222-01

```gherkin
Dado docs/openapi/atria-pos-v0.yaml
Entonces declara openapi 3.0.3 y enlace a doc 07
```

## SC-222-02

```gherkin
Dado scripts/check-openapi-contract.ps1
Cuando se ejecuta en CI local
Entonces cada ruta REST de doc 07 está en el spec y no hay secretos
```

## SC-222-03

```gherkin
Dado DEC-037-openapi-r9
Entonces doc 07 permanece fuente humana y OpenAPI es derivada versionada
```

Evidencia: `docs/openapi/`, `scripts/build-openapi-v0.ps1`, `scripts/ci-local.ps1`, `.github/workflows/ci.yml`.