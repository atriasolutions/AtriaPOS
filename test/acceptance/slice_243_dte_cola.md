# SLICE-243 — Cola DTE R3 (RF-051)

## SC-243-DOC-01

```gherkin
Dado DEC-082 y plan R3
Entonces API-005 exige consultarCertificado para list/retry
```

## SC-243-DOC-02

```gherkin
Dado DEC-083
Entonces auto-retry usa debounce y resumed sin bloquear venta
```

## SC-243-DOC-03

```gherkin
Dado cola con boleta pendiente
Entonces UI supervisor muestra tipo documento en español Chile
```

Evidencia: `packages/core/test/api/dte_service_auth_test.dart`, `dte_auto_retry_policy_test.dart`, `apps/pos_app/test/dte_queue_ui_e2e_test.dart`.

## Cierre

- [x] SC-243-DOC-01…03