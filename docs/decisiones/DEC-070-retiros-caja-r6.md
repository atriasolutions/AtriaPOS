# DEC-070 — Retiros e ingresos de efectivo (RF-042)

- **Estado:** Aceptado
- **Fecha:** 2026-11-30
- **Prioridad:** P1
- **Relacionado:** RF-042, RF-041, SLICE-172/174, API-012

## Contexto

RF-042 está definido pero sin implementación. Los turnos necesitan registrar retiros para compras urgentes e ingresos de cambio sin mezclarlos con ventas.

## Decisión

1. Entidad `ShiftCashMovement`: `retiro` | `ingreso`, `amountClp` &gt; 0, `note` opcional (máx. 200), `actorUserId`, `createdAt`.
2. Solo con **turno abierto** en la tienda.
3. **Permiso registrar:** supervisor y dueño (`Permission.cerrarCaja` o permiso dedicado al implementar 172).
4. **Cajero:** sin registrar en v1 (solo ventas).
5. **Efectivo esperado:**

   `expected = opening + neto_efectivo_ventas + sum(ingresos) - sum(retiros)`

   donde `neto_efectivo_ventas` usa lógica actual `shiftExpectedCashClp` por venta.
6. Retiro que dejaría efectivo esperado negativo: **VALIDACION** (bloquear en core).

## Consecuencias

- Auditoría de movimientos de caja.
- Drift nueva tabla `shift_cash_movements`.

## Actualización de docs

- [x] docs/04 (RF-042)
- [x] docs/07 (API-012)