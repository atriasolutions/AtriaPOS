# DEC-069 — Pago combinado en R6

- **Estado:** Aceptado
- **Fecha:** 2026-11-30
- **Prioridad:** P0
- **Relacionado:** RF-031, SLICE-170/171, API-002

## Contexto

El core ya acepta `payments[]` en checkout; la UI solo envía un medio. Los operadores necesitan efectivo + tarjeta en la misma venta, también con factura (sin trabajo SII nuevo).

## Decisión

1. **Alcance documento:** boleta y factura con receptor completo (RF-097).
2. **Vuelto:** `changeClp` debe coincidir con `sum(amountClp) - totalClp` (regla actual).
3. **UI v1:** modo **Combinado** — efectivo (monto entregado) + uno o dos medios `DEBITO`/`CREDITO` cubriendo el saldo; sin vuelto en tramos tarjeta.
4. **Core:** lista arbitraria de pagos permitida; tests SC-170-* cubren 2+ medios.
5. **Caja:** solo tramos `EFECTIVO` y `changeClp` afectan efectivo esperado del turno.

## Consecuencias

- Positivas: alineación con práctica retail; sin cambio de esquema de venta.
- Deuda: UI táctil multi-paso; impresión ticket sin desglose hasta slice explícito.

## Actualización de docs

- [x] docs/04 (RF-031)
- [x] docs/07 (ejemplo multi-pago)
- [x] docs/25-ola-1