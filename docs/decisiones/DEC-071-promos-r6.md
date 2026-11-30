# DEC-071 — Promociones en R6 (acotación DEC-068)

- **Estado:** Aceptado
- **Fecha:** 2026-11-30
- **Prioridad:** P1
- **Relacionado:** RF-033, SLICE-176/177, DEC-068

## Contexto

DEC-068 excluyó promos y fiado de **R5** (configuración multi-rubro). R6 Ola 2 reintroduce promos básicas sin fiado.

## Decisión

1. **RF-033** se implementa en SLICE-177/178 con alcance v1: descuento % por línea y pack N×M mismo SKU.
2. **RF-034 fiado** permanece **fuera**.
3. Promos aplican antes de `saleTotalClp` y emisión DTE sobre total post-descuento.
4. Sin cupones con código ni promos omnicanal en v1.

## Consecuencias

- Actualizar referencias en doc 24 y RF-099 que citan “promos fuera” solo para R5.

## Actualización de docs

- [x] docs/04 (RF-033 nota R6)
- [x] docs/25-ola-2
- [x] Gate SLICE-176 (`slice_176_gate_ola2.md`, RF-062/022, API-013 borrador)