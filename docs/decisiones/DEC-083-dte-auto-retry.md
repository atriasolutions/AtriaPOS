# DEC-083 — Reintento automático cola DTE

**Estado:** ✅ Aceptada (SLICE-243)  
**Fecha:** 2026-12-03  
**Contexto:** RF-051, DEC-082, Windows POS local-first.

## Decisión

1. **Reconectar v1:** en caja Windows, `AppLifecycleState.resumed` y post-login con sesión activa disparan reintento de cola (sin `connectivity_plus` en este slice).
2. **Debounce:** mínimo **2 minutos** entre ejecuciones automáticas (`DteAutoRetryPolicy.minInterval`).
3. **Canal:** auto-retry invoca `RetryPendingDte` en composición (acción de sistema); la UI supervisor sigue usando `DteService` con `consultarCertificado`.
4. La venta en mostrador **no** espera el auto-retry.

## Referencias

- SLICE-243, doc 14, API-005