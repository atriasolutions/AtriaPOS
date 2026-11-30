# SLICE-176 — Gate Ola 2 R6 (promos, export, alertas)

**Prerrequisito:** Ola 1 en código (SLICE-170–175). **Sin** código en slices 177–182.

| SC | Comportamiento |
|----|----------------|
| SC-176-01 | DEC-071 y [`docs/25-ola-2-backoffice.md`](../../docs/25-ola-2-backoffice.md) en repo; RF-033 en doc 04 con alcance v1 (177/178) |
| SC-176-02 | Promo v1: % línea 1–50 %, pack N×M mismo SKU, redondeo DEC-008; sin cupones, cross-SKU ni fiado; antes de `saleTotalClp` y DTE |
| SC-176-03 | RF-062: columnas CSV mínimas + rango máx. 31 días; `payment_summary` coherente con SLICE-174; borrador API-013 en doc 07 |
| SC-176-04 | RF-022: alertas visibles al operador (badge/lista); umbral `lowStockThreshold`; no duplicar ranking RF-087 (181/182) |
| SC-176-05 | Fila 176 ✅ doc 10; SC-176 en doc 12b; estado técnico Ola 1 en doc 25-plan; pack R6 (169) registrado en commit bundle |
| SC-176-06 | Doc 24: promos fuera R5, sí R6 Ola 2; DEC-068 enlaza DEC-071 |

## SC-176-01

Documentos DEC-071, 25-ola-2; RF-033 amend en doc 04.

## SC-176-02

Alcance promo v1 acordado: % línea y pack N×M; sin fiado ni cupones omnicanal.

## SC-176-03

Export RF-062: columnas mínimas y límite de rango documentado antes de SLICE-179.

## SC-176-04

RF-022 alertas operador vs consulta RF-087 en doc 04 y § ola-2.

## SC-176-05

Trazabilidad plan y matriz; Ola 1 ✅ en maestro R6.

## SC-176-06

Referencias R5/R6 en doc 24 y DEC-068.

## Handoff SLICE-177

- Motor dominio: `applyPromotions` → `CartLine.discountClp` / `promoId` ([`docs/25-ola-2-backoffice.md`](../../docs/25-ola-2-backoffice.md) §177).
- TDD vertical: primero descuento % en una línea; luego pack N×M mismo SKU.
- **Riesgo:** checkout y DTE fake deben usar total **post-descuento** (DEC-071).

**Estado gate:** ✅ Cerrado en documentación 2026-11-30 (pre-código Ola 2). Pack doc R6 (gate 169) incluido en commit `feat(slice-176)`.