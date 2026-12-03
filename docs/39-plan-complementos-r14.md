# 39 — Revisión R14 · Complementos productivos

**Estado:** Gate R14 **cerrado** (255–260 ✅, 2026-12-03).  
**Prerrequisito:** DEC-087 prep; R13 ✅.  
**Gate:** [`39-gate-r14.md`](39-gate-r14.md).  
**Esbozo:** [`39-esbozo-complementos-r14.md`](39-esbozo-complementos-r14.md).  
**DEC frontera:** [`decisiones/DEC-088-r14-complementos-frontera.md`](decisiones/DEC-088-r14-complementos-frontera.md).

## Objetivo

Implementar adaptadores detrás de `BoletaDeliveryPort` y `SaleEmittedComplementPort` con configuración por tienda, tests de comportamiento y runbook — núcleo verde con NoOp.

## DEC-088 (resumen)

1. Adaptadores en **`packages/adapters`**; factory + `dart-define` (`BOLETA_DELIVERY`, webhook URL).
2. Boleta: modos `noop` | `file` | `http` (SLICE-257).
3. SaleEmitted: HTTP opcional, timeout, R-K4 (SLICE-258).
4. Sin cambios contrato API pública salvo runbook (SLICE-259).

## Exclusiones

SII prod, Kora emisor DTE, fiado, ERP, secretos en git.

## Slices (doc 10)

| # | Slice | Capa | Entregable | DEC / RF | DoD |
|---|-------|------|------------|----------|-----|
| 255 | SLICE-255 | Docs | Gate prep R14 + DEC-087 | DEC-087 | SC-255-DOC ✅ |
| 256 | SLICE-256 | Docs | Plan R14 + apertura gate 39 | DEC-088 | SC-256-DOC ✅ |
| 257 | SLICE-257 | Adapters | BoletaDelivery adaptador configurable | DEC-088 | SC-257-* ✅ |
| 258 | SLICE-258 | Adapters | SaleEmitted complement HTTP stub | DEC-088 | SC-258-* ✅ |
| 259 | SLICE-259 | Ops | Runbook config complementos tienda | — | SC-259-OPS ✅ |
| 260 | SLICE-260 | Docs | Cierre gate R14 | — | SC-260-DOC ✅ |

```mermaid
flowchart LR
  s255[255_prep]
  s256[256_gate]
  s257[257_boleta]
  s258[258_kora_stub]
  s259[259_runbook]
  s260[260_cierre]
  s255 --> s256 --> s257 --> s258 --> s259 --> s260
```

## DoD cierre (SLICE-260)

- [x] SLICE-257…259: adapters + runbooks + tests SC-* verdes.
- [x] Filas 255–260 ✅ en doc 10.
- [x] Gate [`39-gate-r14.md`](39-gate-r14.md) y este plan en estado **cerrado**.
- [x] Acceptance `slice_260_cierre_gate_r14.md`.

## DoD apertura (SLICE-256)

- [x] DEC-088 en doc 16 + ADR.
- [x] Filas 255–260 en doc 10.
- [x] Gate [`39-gate-r14.md`](39-gate-r14.md) en estado **abierto**.
- [x] Acceptance `slice_256_gate_r14.md`.
- [x] Sin código adaptador 257+ en este slice.

## Runbooks

| Tema | Archivo |
|------|---------|
| Índice tienda | [`runbooks/r14-complementos-tienda-indice.md`](../runbooks/r14-complementos-tienda-indice.md) |
| Activación | [`runbooks/r14-activacion-complementos-tienda.md`](../runbooks/r14-activacion-complementos-tienda.md) |

## Referencias

- Puertos: `send_sale_boleta.dart`, `sale_emitted_complement_port.dart`
- Doc entregas: [`10-plan-entregas.md`](10-plan-entregas.md) filas 255–260
- Acceptance apertura: `test/acceptance/slice_256_gate_r14.md`