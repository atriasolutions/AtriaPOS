# 25 — Ola 2 · Promoción, export y alertas

**Revisión:** R6 · **Slices:** 176–182  
**Maestro:** [`25-plan-revision-operacion-comercial.md`](25-plan-revision-operacion-comercial.md)

## Objetivo demo

Un supervisor define **10 % en una línea** o **2×1 en pack**, exporta **CSV del mes** para el contador y el POS muestra **badge de stock bajo** en productos bajo umbral.

## Prerrequisitos

- Ola 1 cerrada (recomendado SLICE-174 para columnas de medios en CSV).
- Gate Ola 2 (SLICE-176) con [DEC-071](decisiones/DEC-071-promos-r6.md).

## Alcance promo v1 (DEC-071)

| Tipo | Regla |
|------|--------|
| Descuento % línea | 1–50 % sobre subtotal línea; redondeo CLP DEC-008 |
| Pack N×M | Mismas unidades mismo SKU; N pagadas, M gratis en carrito |
| Tope diario | Opcional por promo; fuera v1 si retrasa 177 |

**Fuera v1:** cupones con código, promos cross-SKU complejas, fiado.

## Slices y DoD

| Slice | Capa | Entregable | DoD |
|-------|------|------------|-----|
| 176 | Docs | Gate Ola 2 | DEC-071 confirmado; acceptance `slice_176_gate_ola2.md` ✅ |
| 177 | Core | Motor `applyPromotions` en carrito | `CartLine.discountClp` / `promoId`; total checkout post-descuento; SC-177-* |
| 178 | App | UI aplicar promo | Supervisor o auto-reglas; SC-178-UI-* |
| 179 | Core | `ExportSalesCsv` rango fechas | UTF-8; columnas mínimas DEC; SC-179-* |
| 180 | App | Pantalla export + guardar archivo | Dueño/supervisor; Windows path; SC-180-UI-* |
| 181 | Core | Alertas RF-022 | Estado persistente o contador; umbral `lowStockThreshold`; SC-181-* |
| 182 | App | Badge / lista alertas | Operación o status strip; SC-182-UI-* |

## Orden TDD

```text
176 Gate
→ 177 tests descuento línea y pack en dominio carrito
→ 178 UI selector promo en Vender (supervisor)
→ 179 export tests (in-memory sales fixture multi-pago)
→ 180 UI export
→ 181 alertas al confirmar venta o listar productos bajo umbral
→ 182 UI badge
```

## SLICE-179 — columnas CSV [propuesta]

`fecha_local`, `sale_id`, `total_clp`, `change_clp`, `document_type`, `dte_status`, `folio`, `status_venta`, `payment_summary` (texto `EFECTIVO:4000;DEBITO:6000`), `seller_code`.

Receptor factura: columna opcional `rut_receptor` solo si flag export en request (PII mínima).

## RF-022 vs RF-087

| RF-087 insights | RF-022 alertas |
|-----------------|----------------|
| Consulta bajo demanda | Estado visible al operador |
| Ranking 30 días | Sin duplicar ranking |
| Umbral efectivo | Mismo umbral por producto |

Implementación: tabla `stock_alerts` o derivado en memoria al abrir turno + invalidar al ajustar stock.

## API nueva (borrador)

**API-013 Export ventas** (definir en doc 07 al abrir 179):

- `POST /v0/stores/{storeId}/reports/sales-export` body `{ fromDate, toDate, includeInvoiceRut?: bool }`
- Response: stream o `{ fileName, csvBase64 }` in-process según DEC-005.

## Riesgos

- Promos y DTE fake: tests con total emitido = total post-descuento.
- Export grandes: límite 31 días alineado RF-086 o 90 días con advertencia.

## Cierre Ola 2

Entregado en `main` (commits `feat(slice-177)` … `feat(slice-182)`). Gate documental SLICE-176. Siguiente: gate Ola 3 SLICE-183.

Commit sugerido: `feat(slice-182): cierre R6 ola 2 promos export alertas`.