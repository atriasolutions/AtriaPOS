# 27 — Revisión R7 · Catálogo negocio de barrio

**Estado:** Gate SLICE-190 ✅; slices código **191–197** ✅ (ola R7 catálogo barrio cerrada en repo).  
**Prerrequisito:** R6 Ola 3 cerrada en código (SLICE-188); discovery [`26-discovery-negocio-barrio.md`](26-discovery-negocio-barrio.md).  
**No sustituye:** multi-rubro R5 [`24-plan-revision-multi-rubro.md`](24-plan-revision-multi-rubro.md).

## Objetivo

Orientar catálogo y alta de producto a **negocios de barrio**: barcode obligatorio cuando el perfil lo indica, preset `negocio_barrio`, marca y categoría por tienda, trazabilidad de ingreso visible en ficha, umbral stock en alta.

## Decisiones de entrada (cerradas)

| ID | Decisión |
|----|----------|
| Q1 | `barcodeRequired` en overrides RF-099 — [DEC-073](decisiones/DEC-073-barcode-required-override.md) |
| Q2 | Nombre único (= descripción operativa) |
| Q3 | Lote/vencimiento en ingreso; ficha solo lectura (SLICE-196) |
| Q4 | Preset `negocio_barrio` (SLICE-192) |
| Q5 | Foto producto postergada (P2) |

## Slices

| # | Slice | Capa | Entregable | RF | DoD |
|---|-------|------|------------|-----|-----|
| 190 | SLICE-190 | Docs | Gate R7 | RF-100 borrador | SC-190-DOC-* ✅ |
| 191 | SLICE-191 | Core | Override `barcodeRequired` + validación create | RF-010, RF-099 | SC-191-* ✅ |
| 192 | SLICE-192 | Core | Preset `negocio_barrio` | RF-099 | SC-192-* ✅ |
| 193 | SLICE-193 | POS | UI alta producto barrio | RF-010 | SC-193-UI-* ✅ |
| 194 | SLICE-194 | Core/POS | Marca en SKU + búsqueda | RF-100 | SC-194-* ✅ |
| 195 | SLICE-195 | Core/POS | Categorías por tienda | RF-100 | SC-195-* ✅ |
| 196 | SLICE-196 | Core/POS | Últimas recepciones (lote/vencimiento) | RF-085 | SC-196-* ✅ |
| 197 | SLICE-197 | Core/POS | Umbral stock bajo en alta | RF-022 | SC-197-* ✅ |

## Fuera de R7 (P2 discovery)

Foto local, peso/dimensiones (DEC-009 sin pesables MVP), FEFO, import RF-013, stock por lote.

## Ola única

Secuencia lineal 191 → 197 (sin olas paralelas). Cada slice: modo Plan → confirmación → modo Agent → commit.

## Gate SLICE-190

Checklist: [`test/acceptance/slice_190_gate_catalogo_barrio.md`](../test/acceptance/slice_190_gate_catalogo_barrio.md).

## Referencias

- Segmento D: doc 01, discovery 26.
- Contratos: doc 07 (amends en 191+).
- Presets existentes: doc 24 §fase 2; nuevo `negocio_barrio` en 192.