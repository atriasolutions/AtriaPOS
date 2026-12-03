# DEC-090 — Frontera R15 emisión SII producción

**Estado:** ✅ Aceptada (SLICE-262)  
**Fecha:** 2026-12-03  
**Contexto:** Prep DEC-089; R3 (DEC-082/083), R13 cert (DEC-086) cerrados; adaptador `http_sii_transport` con `SII_AMBIENTE` existente.

## Decisión

1. **Ambiente producción:** `SII_AMBIENTE=prod` solo en **PC caja de tienda** con piloto cert R13 **CERRADO** y Gate 0 vigente — [`gate0-slice8b-piloto.md`](../gate0-slice8b-piloto.md).
2. **Gateway:** mismo par `SII_GATEWAY=live` + `DteGateway` local (DEC-082); cola y auto-retry DEC-083 sin cambio semántico; **sin** Kora emisor obligatorio.
3. **CAF y folios:** CAF tipo 39 **producción** y certificado `.pfx` en filesystem **local**; rutas vía `dart-define` documentadas en runbook R15 (263+); **nunca** en git, CI, OpenAPI ni chat.
4. **CI y build:** `scripts/ci-local.ps1` y pipelines permanecen en `fake` / `replay`; **prohibido** commitear o fijar `SII_AMBIENTE=prod` en el repositorio.
5. **Rollback:** vuelta documentada a `SII_AMBIENTE=cert` o `SII_GATEWAY=fake` (paridad R13); backup SQLite previo obligatorio en runbooks R15.
6. **Contratos:** sin cambios API pública doc 07 en SLICE-262; activación solo documental/ops hasta cierre gate 267 salvo bug P0 con ADR.
7. **Complementos:** BoletaDelivery y SaleEmitted R14 siguen opcionales; no condicionan emisión prod.

## Consecuencias

- SLICE-262 abre gate 40 sin código producto ni runbooks prod (263+).
- Tests núcleo/adapters en CI sin red SII prod.
- SMTP/WhatsApp nativo en núcleo sigue fuera de R15.

## Referencias

- DEC-082, DEC-086, DEC-089  
- Transporte: `packages/adapters/lib/http_sii_transport.dart`  
- Plan: [`40-plan-sii-produccion.md`](../40-plan-sii-produccion.md)  
- Gate: [`40-gate-r15-sii-produccion.md`](../40-gate-r15-sii-produccion.md)