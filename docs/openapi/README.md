# OpenAPI — API pública v0

| Archivo | Rol |
|---------|-----|
| [`atria-pos-v0.yaml`](atria-pos-v0.yaml) | OpenAPI 3 derivado de [`07-contratos-api-publica.md`](../07-contratos-api-publica.md) |

**Fuente de verdad:** doc **07** (prosa y ejemplos JSON). El YAML se **regenera** con:

```powershell
.\scripts\build-openapi-v0.ps1
```

Validación local (paridad rutas + sin secretos):

```powershell
.\scripts\check-openapi-contract.ps1
```

Incluido en `scripts/ci-local.ps1` (SLICE-222).