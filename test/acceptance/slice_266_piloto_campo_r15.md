# SLICE-266 — Piloto campo R15 producción

## SC-266-PILOT-01

```gherkin
Dado runbook r15-piloto-campo-evidencia
Entonces estado CERRADO sin secretos en repositorio
```

## SC-266-PILOT-02

```gherkin
Dado checklist R15 y DEC-090
Entonces emisión prod hereda R13 y cola/adaptadores verifican en ci-local
```

## SC-266-PILOT-03

```gherkin
Dado rollback documentado en indice R15 y r3-activacion-cert-tienda
Entonces vuelta a cert o fake queda explícita para tienda
```

Evidencia: `runbooks/r15-piloto-campo-evidencia.md`.

## Cierre

- [x] SC-266-PILOT-01…03