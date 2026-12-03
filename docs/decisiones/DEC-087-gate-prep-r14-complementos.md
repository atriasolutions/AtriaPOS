# DEC-087 — Gate preparación R14 (complementos productivos)

**Estado:** ✅ Aceptada (SLICE-255)  
**Fecha:** 2026-12-03  
**Contexto:** R3 y R13 cerrados; RF-052 stub DEC-085; `SaleEmittedComplementPort` DEC-084.

## Decisión

1. **R14** implementa adaptadores **opcionales** detrás de puertos existentes (`BoletaDeliveryPort`, `SaleEmittedComplementPort`), sin cambiar contratos núcleo ni checkout.
2. **Boleta correo/WhatsApp v1 R14:** adaptador que registra/envía vía proveedor configurable **fuera del repo** (archivo local, cola archivos o HTTP); sin credenciales SMTP/WA en git.
3. **Kora venta emitida:** adaptador HTTP **opcional** que reenvía evento DEC-084; fallo complemento no revierte venta (R-K4).
4. **SII producción** y sustitución de `DteGateway` por Kora emisor siguen **fuera** de R14 (DEC-082).
5. Slices de implementación **256+** solo tras plan/gate R14 (SLICE-256).

## Consecuencias

- SLICE-255 solo documentación, DEC y filas doc 10; sin código adaptador en este commit.
- Piloto cert R13 permanece válido con stubs NoOp/default.

## Referencias

- doc 14, DEC-084, DEC-085
- Gate prep: [`39-gate-r14-prep.md`](../39-gate-r14-prep.md)