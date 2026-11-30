# SLICE-190 — Gate R7 catálogo negocio de barrio

**Prerrequisito:** [`docs/26-discovery-negocio-barrio.md`](../../docs/26-discovery-negocio-barrio.md). **Sin** código de producto en slices 191–197.

| SC | Comportamiento |
|----|----------------|
| SC-190-DOC-01 | [`docs/27-plan-revision-catalogo-barrio.md`](../../docs/27-plan-revision-catalogo-barrio.md) con slices 190–197 y decisiones Q1–Q5 |
| SC-190-DOC-02 | [`DEC-073`](../../docs/decisiones/DEC-073-barcode-required-override.md) + fila doc 16 |
| SC-190-DOC-03 | RF-010 amend barrio; RF-099 amend override `barcodeRequired` (borrador v2); **RF-100** catálogo barrio (borrador) en doc 04 |
| SC-190-DOC-04 | Doc 26 §10: Q1, Q2, Q4 cerrados; Q3/Q5 referenciados en doc 27 |
| SC-190-DOC-05 | Fila 190 ✅ doc 10; CHANGELOG; README doc 27 |
| SC-190-DOC-06 | Handoff SLICE-191: tests `CreateProduct` + `store_operational_*` antes de Drift v29 |

## SC-190-DOC-06 — Handoff 191

- Añadir `barcodeRequired` a `StoreOperationalOverrides` (schema version 2 en JSON).
- Validar en dominio `Product.create` / caso de uso `CreateProduct`.
- Default efectivo **false**; grandfather productos sin barcode.
- Amend doc 07 GET/PATCH operational config.

**Estado gate:** ✅ Cerrado en documentación 2026-11-30 (pre-código R7).