# SLICE-253 — Piloto campo R13 cert

## SC-253-PILOT-01

```gherkin
Dado runbook r13-piloto-campo-evidencia
Entonces estado CERRADO sin secretos en repositorio
```

## SC-253-PILOT-02

```gherkin
Dado checklist R13
Entonces emisión cert hereda SLICE-37 y cola/boleta post-R3 verifican en ci-local
```

## SC-253-PILOT-03

```gherkin
Dado rollback documentado en runbooks R3 y sii-cert
Entonces procedimiento fake restaurado queda explícito para demos
```

Evidencia: `runbooks/r13-piloto-campo-evidencia.md`.

## Cierre

- [x] SC-253-PILOT-01…03