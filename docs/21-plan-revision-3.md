# 21 — Revisión R3 · Fiscal núcleo (SII / Kora opcional)

**Estado:** Gate R3 **cerrado** (242–248 ✅, 2026-12-03; gate [`37`](37-gate-r3.md)).  
**Prerrequisito:** R12 ✅ (235–239); prep R3 ✅ (SLICE-240–241, gate [`36`](36-gate-r3-prep.md)); piloto R10 con DTE fake (DEC-074).  
**No confundir con:** [`21-plan-revision-operacion-productos.md`](21-plan-revision-operacion-productos.md) (Bloque A R4, cerrado).  
**Esbozo:** [`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md).  
**Gate:** [`37-gate-r3.md`](37-gate-r3.md).  
**DEC:** [`decisiones/DEC-082-r3-dte-frontera.md`](decisiones/DEC-082-r3-dte-frontera.md).

## Objetivo

Endurecer la emisión DTE **desde el núcleo** (`DteGateway`, cola local), habilitar activación segura en tienda (`fake` → `replay` → `live`) y dejar **Kora como complemento opcional** (doc 14). Sin bloquear la venta en mostrador.

## DEC-082 (resumen)

1. **Emisor v1 R3:** adaptador local; Kora DTE no sustituye checkout.
2. **Modos** (`SII_GATEWAY`): `fake` (default piloto), `replay` (cert/CI sin red), `live` (tienda; cert fuera del repo).
3. **Cola DTE:** estados visibles; reintentos; venta confirmada con `PENDIENTE_DTE` si aplica.
4. **RF-052** solo en SLICE-247, tras cola/gateway operativos (243–245).

## Exclusiones

Certificados o contraseñas en git; ERP; Transbank live; emisor Kora obligatorio; RF-052 antes de 247.

## Slices (doc 10)

| # | Slice | Capa | Entregable | RF / DEC | DoD |
|---|-------|------|------------|----------|-----|
| 242 | SLICE-242 | Docs | Plan R3 + apertura gate | DEC-082 | SC-242-DOC ✅ |
| 243 | SLICE-243 | Core/POS | Cola DTE: reintentos, estados, UI supervisor | RF-051 | SC-243-* ✅ |
| 244 | SLICE-244 | Adapters | Gateway `replay` en tests/CI; doc `SII_GATEWAY` tienda | RF-050, DEC-020 | SC-244-* ✅ |
| 245 | SLICE-245 | Ops | Runbook activación cert en tienda post-R10 | RF-003 | SC-245-OPS ✅ |
| 246 | SLICE-246 | Adapters | Evento venta emitida vía `ComplementPort` (stub Kora) | doc 14 | SC-246-* ✅ (`complement`) |
| 247 | SLICE-247 | Core/POS | RF-052 envío boleta | RF-052 | SC-247-* ✅ |
| 248 | SLICE-248 | Docs | Cierre gate R3 | — | SC-248-DOC ✅ |

**TDD:** comportamiento en `packages/core` y UI en `apps/pos_app`; doc [`07`](07-contratos-api-publica.md) + OpenAPI al cambiar contratos.

```mermaid
flowchart LR
  s242[242_plan]
  s243[243_cola]
  s244[244_gateway]
  s245[245_runbook]
  s246[246_kora_stub]
  s247[247_RF052]
  s248[248_cierre]
  s242 --> s243 --> s244 --> s245 --> s246 --> s247 --> s248
```

### Base técnica existente

[OBSERVADO] SLICE-5/8/21/37: `FakeDteGateway`, `SiiCertReplayDteGateway`, `SiiLiveDteGateway`, `createDteGateway` en `packages/adapters/lib/dte_gateway_factory.dart`. R3 **ordena y endurece**, no reemplaza ese núcleo.

## Runbooks

| Tema | Archivo |
|------|---------|
| Índice piloto SII | [`runbooks/sii-piloto-indice.md`](../runbooks/sii-piloto-indice.md) |
| Certificación | [`runbooks/sii-cert.md`](../runbooks/sii-cert.md) |
| Evidencia piloto | [`runbooks/sii-cert-pilot-evidence.md`](../runbooks/sii-cert-pilot-evidence.md) |
| Piloto tienda R10 | [`runbooks/tienda-piloto-indice.md`](../runbooks/tienda-piloto-indice.md) |

Activación en tienda: [`runbooks/r3-activacion-cert-tienda.md`](../runbooks/r3-activacion-cert-tienda.md).

## DoD apertura (SLICE-242)

- [x] DEC-082 en doc 16 + ADR.
- [x] Filas 242–248 en doc 10.
- [x] Gate [`37-gate-r3.md`](37-gate-r3.md) y cierre prep [`36-gate-r3-prep.md`](36-gate-r3-prep.md).
- [x] Acceptance `slice_242_gate_r3.md`.
- [x] **Sin** código fiscal 243+ en este slice.

## DoD cierre (SLICE-248)

- [x] SLICE-243…247: tests SC-* verdes + acceptance en `test/acceptance/`.
- [x] DEC-083…085 registrados en doc 16.
- [x] Filas 242–248 ✅ en doc 10.
- [x] Gate [`37-gate-r3.md`](37-gate-r3.md) y este plan en estado **cerrado**.
- [x] Acceptance `slice_248_cierre_gate_r3.md`.

## Referencias

- Plan entregas: [`10-plan-entregas.md`](10-plan-entregas.md) filas 242–248
- Acceptance apertura: `test/acceptance/slice_242_gate_r3.md`
- Prep: DEC-081, SLICE-241
- Núcleo/Kora: [`14-nucleo-y-complementos-kora.md`](14-nucleo-y-complementos-kora.md)