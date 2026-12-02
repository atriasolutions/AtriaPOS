# 31 — Gate plataforma R9 (Gate C, slice 221)

**Estado:** 221 ✅ · **222** pendiente (OpenAPI).  
**Prerrequisito:** Gate B código 216–220 ✅ ([`30-gate-catalogo-p2.md`](30-gate-catalogo-p2.md)).  
**Plan madre:** [`29-plan-revision-higiene-catalogo.md`](29-plan-revision-higiene-catalogo.md).

## Objetivo

Fijar **dónde corre el POS** y **dónde corre el companion** en R9, sin ambigüedad para QA, piloto e instalación.

## Alcance gate 221

| Entregable | DEC | Notas |
|------------|-----|-------|
| DEC-026 canónica | DEC-026 | [`DEC-026-plataforma-r9.md`](decisiones/DEC-026-plataforma-r9.md) |
| Enmienda RNF-003 | — | POS Windows; Android = companion |
| Runbook instalación | — | [`runbooks/r9-platform-windows-pos.md`](../runbooks/r9-platform-windows-pos.md) |
| Acceptance SC-221-DOC | — | `test/acceptance/slice_221_platform_dec026.md` |

## Fuera de gate 221

- Generación OpenAPI → **SLICE-222** (DEC-037).
- Certificación Google Play / firma APK → fuera salvo piloto explícito.
- macOS/Linux build de `pos_app` → no objetivo R9.

## DoD (SC-221-DOC)

- [x] DEC-026 en archivo dedicado y fila ✅ en doc 16.
- [x] Doc 31 (este archivo) y fila 221 ✅ en doc 10.
- [x] RNF-003 acotado a DEC-026.
- [x] Runbook Windows piloto.
- [x] Próximo slice documentado: **222**.

## Referencias

- Companion: [`22-plan-companion-web.md`](22-plan-companion-web.md)
- CI: [`scripts/ci-local.ps1`](../scripts/ci-local.ps1)