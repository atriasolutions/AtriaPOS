# 25 — Ola 1 · Caja y cobro en mostrador

**Revisión:** R6 · **Slices:** 169–175  
**Maestro:** [`25-plan-revision-operacion-comercial.md`](25-plan-revision-operacion-comercial.md)

## Objetivo demo

El cajero cobra **$50.000** con **$20.000 efectivo + $30.000 débito**, ve el desglose al confirmar, un supervisor registra un **retiro de $5.000** y al **cerrar caja** aparecen totales por medio y efectivo esperado coherente.

## Prerrequisitos

- Gate R6 cerrado (SLICE-169, DEC-069/070).
- Tests verdes hasta SLICE-167.
- Contrato checkout ya admite `payments[]` ([API-002](07-contratos-api-publica.md)); UI es la brecha principal.

## Slices y definición de hecho

| Slice | Capa | Entregable | DoD |
|-------|------|------------|-----|
| 169 | Docs | Gate R6 | SC-169-*; filas 169+ en doc 10 |
| 170 | Core | Comportamiento multi-pago | SC-170-01…08 en `confirm_checkout_test`; sin cambio de contrato si tests pasan con impl actual |
| 171 | App | UI combinado boleta/factura | SC-171-UI-01…06; keys `checkout_combined_*` |
| 172 | Core | `ShiftCashMovement` + API | Drift migración; `RecordShiftCashMovement`; API-012; SC-172-* |
| 173 | App | Pantalla movimientos caja | Menú operación; SC-173-UI-* |
| 174 | Core | Cierre enriquecido | `shiftExpectedCashClp` + movimientos; `ShiftCloseReport.paymentTotals`; amend API-003 response |
| 175 | App | Cierre UI + dialog post-venta | `close_shift_screen`; `checkout_result_dialog` con líneas de pago y vuelto |

## Orden TDD recomendado

```text
169 Gate (solo docs)
→ 170 test combinado core (red primero)
→ 171 UI checkout_panel (mínimo: efectivo + 1 tarjeta; luego 2 tarjetas)
→ 172 dominio + repo in-memory → drift → API
→ 173 UI movimientos (depende 172)
→ 174 close_shift + shift_cash_math tests (multi-pago + movimientos)
→ 175 UI cierre y dialog (depende 174 y 171)
```

### SLICE-170 — escenarios mínimos (acceptance)

| ID | Comportamiento |
|----|----------------|
| SC-170-01 | Efectivo $6.000 + débito $4.000, total $10.000, change 0 → venta con 2 pagos |
| SC-170-02 | Efectivo $12.000, total $10.000, change $2.000 |
| SC-170-03 | Factura documento + 2 medios → `dteDocumentType` 33 |
| SC-170-04 | Suma pagos &lt; total → `VALIDACION` |
| SC-170-05 | `changeClp` distinto de exceso → `VALIDACION` |
| SC-170-06 | Solo tarjeta por total completo (regresión) |
| SC-170-07 | Vuelto con combinado: efectivo entregado &gt; tramo asignado a efectivo |
| SC-170-08 | Cierre turno: `shiftExpectedCashClp` con venta combinada solo suma tramo efectivo neto |

### SLICE-171 — UI (DEC-069)

1. Tras elegir documento (boleta/factura), selector de modo: **Un medio** | **Combinado**.
2. Combinado: paso A monto efectivo entregado → paso B medio tarjeta y monto (= saldo o editable si supervisor).
3. Mostrar saldo pendiente en tiempo real.
4. Enviar `CheckoutRequest` con `payments` de 2–3 ítems y `changeClp` calculado.
5. Mantener colores medios existentes en `checkout_panel.dart`.
6. Factura: mismo flujo con validación receptor previa.

**Keys sugeridos:** `checkout_mode_combined`, `checkout_cash_amount_field`, `checkout_card_method_debito`, `checkout_pending_clp_label`, `checkout_confirm_combined_button`.

### SLICE-172–173 — RF-042

- Dominio: `ShiftCashMovementKind.retiro | ingreso`.
- Permiso: `Permission.registrarMovimientoCaja` — supervisor y dueño (DEC-070); cajero solo lista lectura del propio turno opcional v2.
- `note` opcional, máx. 200 caracteres.
- Auditoría categoría CONFIG o nueva CAJA según doc 04 amend.
- Drift: tabla `shift_cash_movements`.

### SLICE-174–175 — RF-041

- Agregar al reporte de cierre mapa `{ EFECTIVO: n, DEBITO: n, CREDITO: n, OTRO: n }` sobre ventas no anuladas.
- `expectedCashClp = opening + ventas_efectivo_netas + ingresos - retiros` (DEC-070).
- Dialog post-venta: lista `payments` desde response ampliado o consulta venta — preferir incluir en `CheckoutResponse` lista de medios en SLICE-174 si falta.

## Dependencias

```mermaid
flowchart LR
  S169[169]
  S170[170]
  S171[171]
  S172[172]
  S173[173]
  S174[174]
  S175[175]
  S169 --> S170 --> S171
  S169 --> S172 --> S173
  S170 --> S174
  S172 --> S174 --> S175
  S171 --> S175
```

## Fuera de Ola 1

- Impresión ticket.
- Conciliación Transbank.
- Promos que alteren total en cobro (Ola 2).

## Cierre Ola 1

Último slice entregable: **175**. Commit sugerido: `feat(slice-175): cierre R6 ola 1 caja y cobro combinado`. Actualizar matriz 12b con SC-170…175.