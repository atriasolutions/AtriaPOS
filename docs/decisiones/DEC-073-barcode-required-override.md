# DEC-073 — Código de barras obligatorio por perfil de tienda (R7)

**Estado:** Aceptado (2026-11-30)  
**Prioridad:** P1  
**Relacionado:** RF-010 amend, RF-099, RF-100, SLICE-190–193  
**Origen:** [`26-discovery-negocio-barrio.md`](../26-discovery-negocio-barrio.md) Q1

## Contexto

Negocios de barrio operan con escaneo como flujo principal. Hoy RF-010 permite crear productos sin barcode. Se necesita política configurable sin forzar a todas las plantillas enterprise.

## Opciones consideradas

| Opción | Pros | Contras |
|--------|------|---------|
| A — Barcode siempre obligatorio | Simple | Rompe plantillas sin escáner |
| B — Override `barcodeRequired` en perfil tienda | Alineado DEC-067; preset `negocio_barrio` | Un flag más en schema v2 overrides |
| C — Generar código interno si vacío | Sin rechazos | Confunde con EAN de fabricante |

## Decisión

1. Nuevo override **`barcodeRequired`** (booleano, `null` = sin cambio respecto a plantilla).
2. Default efectivo: **false** si plantilla y overrides no lo activan.
3. Preset documental **`negocio_barrio`** (SLICE-192) activará `barcodeRequired: true`.
4. Si el flag efectivo es **true**, `CreateProduct` (y alta equivalente) rechaza con `VALIDACION` cuando `barcode` ausente o vacío.
5. Productos **ya existentes** sin barcode no se invalidan (solo validación en **creación**; actualización en slice futuro si aplica).
6. Solo **dueño** puede `PATCH` el override (misma regla RF-099 / DEC-067).
7. Un solo campo **nombre** en catálogo; el feedback «descripción» se cubre con el nombre en ticket (Q2 cerrado, sin columna `description`).

## Consecuencias

- Amend RF-099 lista de overrides v2; amend DEC-067 tabla flags cuando se implemente 191.
- Doc 07: `effectiveFeatures` incluirá señal derivada del override (p. ej. feature catálogo) en implementación 191.
- No altera `PERMITIR_DUPLICADO_BARCODE` (DEC-010).

## Implementación

| Slice | Entregable |
|-------|------------|
| 190 | Gate, RF-100 borrador, este DEC |
| 191 | Override + validación dominio |
| 192 | Preset `negocio_barrio` |
| 193 | UI alta producto |