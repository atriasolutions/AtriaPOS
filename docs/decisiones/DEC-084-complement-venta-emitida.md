# DEC-084 — Evento complemento venta emitida

**Estado:** ✅ Aceptada (SLICE-246)  
**Fecha:** 2026-12-03  
**Contexto:** doc 14 R-K1…R-K4; plan R3 slice 246.

## Decisión

1. Tras DTE **EMITIDA** en venta, el núcleo invoca `SaleEmittedComplementPort.onSaleEmitted` con datos mínimos (store, sale, folio, total).
2. Implementación por defecto: `NoOpSaleEmittedComplementPort`; Kora futuro detrás del mismo puerto en `packages/adapters`.
3. Error del complemento **no** revierte venta ni estado DTE (R-K4).

## Referencias

- doc 14, `emit_sale_dte.dart`, SLICE-246