# SLICE-242 — Gate R3 fiscal (apertura plan)

## SC-242-DOC-01

```gherkin
Dado prep R3 cerrado
Entonces slices 242–248 definidos en doc 10 y plan 21-plan-revision-3
```

## SC-242-DOC-02

```gherkin
Dado DEC-082
Entonces emisor v1 es DteGateway local con modos fake, replay y live
Y RF-052 queda en slice 247
```

## SC-242-DOC-03

```gherkin
Dado exclusiones gate 37
Entonces certificados en repo, Kora obligatorio y Transbank live quedan fuera
```

## SC-242-DOC-04

```gherkin
Dado SLICE-242
Entonces no hay código de implementación fiscal 243+ en el commit
```

Evidencia: `docs/21-plan-revision-3.md`, `docs/37-gate-r3.md`, `docs/decisiones/DEC-082-r3-dte-frontera.md`, `docs/36-gate-r3-prep.md` cerrado.

## Cierre

- [x] SC-242-DOC-01…04