# DEC-081 — Gate preparación revisión 3 (fiscal / Kora)

**Estado:** ✅ Aceptada (SLICE-241)  
**Fecha:** 2026-12-03  
**Contexto:** Post R12; cola C-3 en doc 33. Sin emisión SII live en este gate.

## Decisión

1. La **revisión 3** se planifica como programa documental primero: gate [`36-gate-r3-prep.md`](../36-gate-r3-prep.md) + ampliación [`20b-esbozo-revision-3.md`](../20b-esbozo-revision-3.md).
2. **Frontera núcleo / Kora** (doc 14): el POS conserva turno, venta y cola DTE local; Kora sigue **complemento opcional** hasta DEC explícita de canal productivo.
3. **RF-052** (envío boleta correo/WhatsApp) queda **deferido** hasta existir DTE live y gateway de envío acordado (C-1); no se implementa en SLICE-241.
4. Los slices de implementación fiscal (adaptador live, certificados en tienda, etc.) **no** se abren hasta cierre del gate de preparación y plan `21-plan-revision-3.md` (borrador en 20b).

## Consecuencias

- SLICE-240 cierra deuda A-2 (e2e + `ci-local`).
- SLICE-241 solo documentación, DEC y acceptance; cero código producto fiscal.
- Piloto R10 con `DteGateway` fake permanece válido.

## Referencias

- doc 14, doc 20b, doc 33 C-3 / C-1
- R12 cerrado: doc 35