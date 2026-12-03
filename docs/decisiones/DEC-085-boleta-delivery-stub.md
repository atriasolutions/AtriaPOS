# DEC-085 — Envío boleta RF-052 stub en núcleo

**Estado:** ✅ Aceptada (SLICE-247)  
**Fecha:** 2026-12-03  
**Contexto:** DEC-082 encadena RF-052 a 247; plan R3.

## Decisión

1. Caso de uso `SendSaleBoleta` + API `sendBoletaDelivery`; canal `CORREO` | `WHATSAPP`.
2. Solo con venta `dteStatus` **EMITIDA**; validación de destino en núcleo.
3. Puerto `BoletaDeliveryPort` con implementación por defecto `NoOpBoletaDeliveryPort` (sin SMTP, sin API WhatsApp en MVP).
4. Proveedor real (correo transaccional / WhatsApp Business) en adaptador futuro, sin acoplar checkout.

## Referencias

- RF-052, doc 07, SLICE-247