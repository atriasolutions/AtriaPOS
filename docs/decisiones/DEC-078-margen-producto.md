# DEC-078 — Margen por producto (SLICE-236)

**Estado:** aceptado  
**RF:** RF-061  
**Slice:** SLICE-236

## Decisión

- `costClp` opcional, entero CLP ≥ 0, editable solo con `configurarCatalogo`.
- Exposición de costo en API/UI solo si el rol tiene `consultarReportes` (supervisor/dueño).
- Margen: `marginClp = salePriceClp − costClp`; `marginPercent = round((marginClp × 100) / salePriceClp)` sobre **precio de venta** (no markup sobre costo).
- Sin costo cargado: margen y % en listado son null («sin dato»).

## Alternativas descartadas

- Mostrar costo al cajero en lista stock — filtra confidencialidad comercial.
- Margen sobre costo (markup) — distinto a práctica retail habitual en tienda.

## Consecuencias

- No histórico de costo ni BI; snapshot de catálogo actual.