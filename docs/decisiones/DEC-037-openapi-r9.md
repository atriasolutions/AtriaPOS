# DEC-037 — OpenAPI desde contrato 07 (R9)

**Estado:** ✅ Cerrado gate SLICE-222  
**Prioridad:** P2  
**Slice:** 222  
**Relacionado:** [`07-contratos-api-publica.md`](../07-contratos-api-publica.md)

## Decisión

1. **Fuente humana:** doc **07** sigue siendo canónico para ejemplos y reglas de negocio.
2. **Artefacto machine-readable:** `docs/openapi/atria-pos-v0.yaml` (OpenAPI **3.0.3**), regenerable con `scripts/build-openapi-v0.ps1`.
3. **Verificación:** `scripts/check-openapi-contract.ps1` en `ci-local` y GitHub Actions — paridad de rutas REST documentadas en 07, sin secretos en el spec.
4. **Runtime:** API sigue **in-process** en MVP (DEC-005); OpenAPI orienta mocks, Postman e integraciones futuras.

## Mantenimiento

Al añadir o cambiar un endpoint en doc 07 (`### \`METHOD /path\``):

1. Actualizar prosa y tests de comportamiento.
2. Regenerar OpenAPI y commitear junto al cambio de contrato.

## Criterio de hecho (SC-222)

Acceptance `test/acceptance/slice_222_openapi_dec037.md`; gate C en [`31-gate-plataforma-r9.md`](../31-gate-plataforma-r9.md).