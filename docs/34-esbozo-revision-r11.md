# 34 — Revisión R11 · Paridad caja/inventario (WinPOS light)

**Estado:** Gate R11 **cerrado** (229–233 ✅, 2026-12-02).  
**Inventario / cola:** [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md).  
**Gate checklist:** [`34-gate-r11.md`](34-gate-r11.md).  
**DEC:** [`DEC-075-r11-caja-inventario.md`](decisiones/DEC-075-r11-caja-inventario.md).  
**No sustituye:** R3 SII/Kora ([`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md)).

## Objetivo

Enriquecer **una tienda** con hold de carrito, anulación coherente con lotes FEFO y lista de reposición desde umbral — sin cotización, OC, fiado ni fiscal live.

## DEC-075 (resumen)

1. **Hold** no es cotización ni preventa: carros `held` ligados al **turno abierto**; tope 3; al cerrar turno se **descartan**.
2. **Reposición** no es orden de compra: solo cantidad sugerida = umbral efectivo − stock.
3. **Void + lote** es corrección de RF-032/085 (v1 R9 no reponía tramos FEFO).

## Slices (doc 10)

| # | Slice | Capa | Entregable | RF | DoD |
|---|-------|------|------------|-----|-----|
| 229 | SLICE-229 | Docs | Gate R11 + DEC-075 | — | SC-229-DOC ✅ |
| 230 | SLICE-230 | Core | Restaurar lotes FEFO al anular | RF-032 + RF-085 | SC-230-* ✅ |
| 231 | SLICE-231 | Core/POS | Hold carrito (máx. N/turno, etiqueta) | RF-030 ext. | SC-231-* ✅ |
| 232 | SLICE-232 | Core/POS | `listRestockSuggestions` | RF-022 ext. | SC-232-* ✅ |
| 233 | SLICE-233 | Docs | Cierre gate | — | SC-233-DOC ✅ |

**TDD:** tests de comportamiento en `packages/core`; actualizar [`07`](07-contratos-api-publica.md) y regenerar OpenAPI (`scripts/build-openapi-v0.ps1`) al cerrar contratos.

```mermaid
flowchart LR
  s229[229_gate]
  s230[230_void_FEFO]
  s231[231_hold]
  s232[232_reposicion]
  s233[233_cierre]
  s229 --> s230 --> s231 --> s232 --> s233
```

## Fuera de R11 (siguen en doc 33)

PLU, RF-061 margen, cliente habitual factura, RF-052, e2e `pos_app` (A-2: slice de calidad **antes** de 231 si CI es bloqueante).

## DoD de apertura (SLICE-229)

- [x] DEC-075 en doc 16 + ADR.
- [x] Filas 229–233 en doc 10.
- [x] Acceptance `slice_229_gate_r11.md`.
- [x] **Sin** código de hold/void-lote/reposición en este slice.

## Referencias

- Plan entregas: [`10-plan-entregas.md`](10-plan-entregas.md) filas 229–233
- Acceptance apertura: `test/acceptance/slice_229_gate_r11.md`  
- Acceptance cierre: `test/acceptance/slice_233_cierre_gate_r11.md`
- Prerrequisito: R10 cerrado [`32-plan-revision-piloto-r10.md`](32-plan-revision-piloto-r10.md)
