# DEC-009 — Enmienda catálogo P2 (R9)

**Estado:** ✅ Decidido (gate SLICE-215, 2026-12-02)  
**Prioridad:** P1  
**Slices:** 215 (gate), 218 (datos)  
**Referencia original:** [DEC-006…010](DEC-006-010-precios-catalogo.md) — sin pesables en MVP, stock `int`.

## Decisión

1. **Stock y venta** siguen en **unidades enteras** (`int`). No hay precio por kilogramo ni integración balanza en R9.
2. **Peso y dimensiones** (gramos, cm) son **opcionales en ficha** y **solo informativos**; no alteran stock ni checkout (RF-109, SLICE-218).
3. **Venta por peso / balanza / etiquetas pesables** queda **parqueada** hasta hardware y DEC dedicada.

## Alternativas descartadas

- Venta por kg en caja sin balanza: rompe DEC-009 original y RF-021.
- Peso como driver de stock: fuera de alcance Gate B.

## Impacto

`Product` / ficha / Drift campos opcionales en SLICE-218; sin cambio en `AddCartLine` por peso.

## Relación discovery

[`26-discovery-negocio-barrio.md`](../26-discovery-negocio-barrio.md) P2-2: solo dimensión **informativa** en R9; FEFO/lote en 219–220.