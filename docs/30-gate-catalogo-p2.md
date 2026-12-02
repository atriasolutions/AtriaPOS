# 30 — Gate catálogo P2 (R9 Gate B)

**Estado:** Gate B **210–220** ✅. Gate C: [`31`](31-gate-plataforma-r9.md).  
**Prerrequisito:** Gate A cerrado (211–213; 214 N/A).  
**Plan madre:** [`29-plan-revision-higiene-catalogo.md`](29-plan-revision-higiene-catalogo.md).

## Objetivo

Entregar catálogo **barrio P2** sin nube, sin import colaborativo (RF-013 complemento) y **sin venta por peso** en caja.

## Alcance Gate B

| Slice | Entregable | RF | Notas |
|-------|------------|-----|-------|
| 215 | Gate + DEC-009 enmienda | RF-108/109 borrador → listos | Este documento |
| 216 | Foto local por SKU (core) | RF-108 | Archivo en disco, ruta en DB |
| 217 | Foto en alta y Vender (UI) | RF-108 | Sin CDN |
| 218 | Peso/dimensiones ficha | RF-109, DEC-009-R9 | Solo lectura operativa |
| 219 | Stock por lote | RF-085 ext. | Extensión movimientos |
| 220 | FEFO en checkout | RF-085 ext. | Solo SKU con lote activo |

## Fuera de Gate B (parqueado)

- Import masivo RF-013 / P2-4 discovery.
- Venta por peso, balanza, etiquetas Variables Weight.
- Foto en nube u omnicanal.

## Decisiones cerradas en gate 215

| ID | Tema | Artefacto |
|----|------|-----------|
| DEC-009-R9 | Peso/dimensiones informativos; sin kg | [`DEC-009-enmienda-r9.md`](decisiones/DEC-009-enmienda-r9.md) |
| Q5 (doc 26) | Foto producto v1 | **(b)** archivo local por SKU → slices 216–217 |

## Mapeo discovery → slices

| Discovery | Slice |
|-----------|-------|
| P2-1 Foto local | 216–217 |
| P2-2 Peso/dimensiones (sin venta kg) | 218 |
| P2-3 Lote / FEFO | 219–220 |

## DoD gate (SC-215-DOC)

- RF-108 y RF-109 sin marca «borrador gate 215» en doc 04.
- Fila 215 ✅ en doc 10.
- Acceptance `test/acceptance/slice_215_gate_catalogo_p2.md`.
- Próximo código: **SLICE-216** (foto core).

## Contratos

Nuevos campos de catálogo se documentarán en [`07-contratos-api-publica.md`](07-contratos-api-publica.md) al cerrar cada slice de implementación (216+), no en este gate.