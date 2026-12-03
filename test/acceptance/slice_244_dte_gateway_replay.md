# SLICE-244 — Gateway replay y doc SII_GATEWAY

## SC-244-DOC-01

```gherkin
Dado plan R3
Entonces runbook r3-dte-gateway-modos documenta fake, replay y live
```

## SC-244-01

```gherkin
Dado createDteGateway en modo replay
Entonces devuelve SiiCertReplayDteGateway
```

## SC-244-02

```gherkin
Dado checkout con factory replay y cert válido
Entonces dteStatus EMITIDA sin red SII
```

Evidencia: `packages/adapters/test/dte_gateway_factory_test.dart`, `runbooks/r3-dte-gateway-modos.md`.

## Cierre

- [x] SC-244-DOC-01
- [x] SC-244-01 / 02