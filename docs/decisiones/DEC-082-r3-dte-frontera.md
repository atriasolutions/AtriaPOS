# DEC-082 — Frontera DTE revisión 3 (núcleo vs Kora)

**Estado:** ✅ Aceptada (SLICE-242)  
**Fecha:** 2026-12-03  
**Contexto:** Plan R3 autorizado; prep DEC-081; adaptadores DTE ya en adapters (SLICE-5/8).

## Decisión

1. **Canal emisor v1 R3:** el POS emite vía **`DteGateway` local** (`FakeDteGateway`, `SiiCertReplayDteGateway`, `SiiLiveDteGateway`). Kora como emisor DTE centralizado permanece **complemento opcional** (doc 14) hasta DEC posterior.
2. **Modos de gateway** (`DteGatewayMode` / `dart-define` `SII_GATEWAY`):
   - `fake` — default en piloto y desarrollo; sin red SII.
   - `replay` — certificados y escenarios en entorno controlado; **CI sin red** hacia SII.
   - `live` — tienda con certificado y folios fuera del proceso de build; activación solo vía runbook (SLICE-245).
3. **Cola DTE:** la confirmación de venta no depende de éxito instantáneo SII; el estado operativo del turno vive en POS; reintentos y supervisión en SLICE-243 (RF-051).
4. **RF-052** (correo/WhatsApp): implementación encadenada a **SLICE-247**, solo después de cola/gateway y runbook de tienda (243–245) con tests verdes.

## Consecuencias

- SLICE-242 abre gate 37 sin código producto.
- Tests núcleo siguen sin Kora; complemento en SLICE-246 con tag `complement`.
- Certificados y contraseñas nunca en repo ni en OpenAPI.

## Referencias

- DEC-081, DEC-020, doc 14 R-K1…R-K6
- Factory: `packages/adapters/lib/dte_gateway_factory.dart`
- Plan: [`21-plan-revision-3.md`](../21-plan-revision-3.md)