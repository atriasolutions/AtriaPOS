# 39 — Revisión R14 · Complementos productivos

**Estado:** Plan **borrador** (prep SLICE-255 ✅; gate abierto en SLICE-256).  
**Prerrequisito:** DEC-087; R13 ✅.  
**Gate:** [`39-gate-r14.md`](39-gate-r14.md) (SLICE-256).  
**Esbozo:** [`39-esbozo-complementos-r14.md`](39-esbozo-complementos-r14.md).

## Objetivo

Implementar adaptadores detrás de `BoletaDeliveryPort` y `SaleEmittedComplementPort` con configuración por tienda, tests de comportamiento y runbook — núcleo verde con NoOp.

## Exclusiones

SII prod, Kora emisor DTE, fiado, ERP, secretos en git.

## Slices (doc 10)

| # | Slice | Capa | Entregable | DEC / RF | DoD |
|---|-------|------|------------|----------|-----|
| 255 | SLICE-255 | Docs | Gate prep R14 + DEC-087 | DEC-087 | SC-255-DOC ✅ |
| 256 | SLICE-256 | Docs | Plan R14 + apertura gate 39 | DEC-087 | SC-256-DOC |
| 257 | SLICE-257 | Adapters | BoletaDelivery adaptador configurable | DEC-085 ext. | SC-257-* |
| 258 | SLICE-258 | Adapters | SaleEmitted complement HTTP stub | DEC-084 ext. | SC-258-* |
| 259 | SLICE-259 | Ops | Runbook config complementos tienda | — | SC-259-OPS |
| 260 | SLICE-260 | Docs | Cierre gate R14 | — | SC-260-DOC |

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

## Referencias

- Puertos: `send_sale_boleta.dart`, `sale_emitted_complement_port.dart`
- Doc entregas: [`10-plan-entregas.md`](10-plan-entregas.md) filas 255–260