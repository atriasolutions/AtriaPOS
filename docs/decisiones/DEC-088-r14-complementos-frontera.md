# DEC-088 — Frontera complementos R14 (adaptadores)

**Estado:** ✅ Aceptada (SLICE-256)  
**Fecha:** 2026-12-03  
**Contexto:** Gate prep DEC-087; puertos DEC-084/085 en `packages/core`.

## Decisión

1. **Ubicación:** implementaciones productivas viven en **`packages/adapters`**; el núcleo conserva puertos y casos de uso sin depender de red ni SMTP.
2. **BoletaDelivery v1 (SLICE-257):** adaptador **`file`** (append JSONL local fuera del repo) y modo **`http`** (webhook POST genérico); selección vía factory/`dart-define` `BOLETA_DELIVERY` (`noop` | `file` | `http`). Credenciales solo en entorno local.
3. **SaleEmitted v1 (SLICE-258):** adaptador HTTP opcional hacia URL configurada; timeout corto; error **no** revierte venta (R-K4, DEC-084).
4. **Cableado:** `PosComposition` usa factory análoga a `createDteGateway`; default `NoOp` / `NoOpSaleEmittedComplementPort`.
5. **Contratos API públicos:** sin cambios en doc 07 salvo documentar variables de despliegue en runbook (SLICE-259); OpenAPI sin endpoints de complemento externo.
6. **RF-052** en núcleo permanece; el adaptador **entrega** lo que el caso de uso ya validó (correo/WA).

## Consecuencias

- SLICE-256 abre gate 39 sin código adaptador.
- Tests: comportamiento adaptadores en `packages/adapters/test`; núcleo con fakes existentes.
- Kora DTE emisor sigue fuera de alcance.

## Referencias

- DEC-087, DEC-084, DEC-085, doc 14
- Plan: [`39-plan-complementos-r14.md`](../39-plan-complementos-r14.md)