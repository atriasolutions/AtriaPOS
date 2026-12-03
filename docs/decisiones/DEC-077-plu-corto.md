# DEC-077 — PLU corto por tienda (SLICE-235)

**Estado:** ✅ Decidido (2026-12-03)  
**Prioridad:** P1  
**Gate:** R12 (en apertura)

## Decisión

1. Campo opcional `shortPlu` por producto, **único por tienda** si no vacío.
2. Formato: 1–16 caracteres `A-Z`, `0-9`, guion; se persiste en **mayúsculas**.
3. Búsqueda en Vender: coincidencia **exacta** (prioridad sobre barcode) y coincidencia parcial en texto libre.
4. Sin catálogo global ni sync Kora en este slice.

## Impacto

`products.short_plu`, `ProductRepository.findByShortPlu`, UI alta producto, `ProductSearchItem.shortPlu`.