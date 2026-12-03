# SLICE-248 — Cierre gate R3 fiscal

## SC-248-DOC-01

```gherkin
Dado slices 242–247 cerrados con tests verdes
Entonces filas 242–248 marcadas en doc 10
```

## SC-248-DOC-02

```gherkin
Dado DEC-082…085
Entonces emisor local, cola DTE, gateway modos, complemento y RF-052 stub acotados al gate
```

## SC-248-DOC-03

```gherkin
Dado exclusiones del gate 37
Entonces Kora obligatorio, certificados en repo y SII sustituyendo checkout siguen fuera
```

Evidencia: `docs/37-gate-r3.md`, `docs/21-plan-revision-3.md`, acceptance `slice_243_*` … `slice_247_boleta_delivery.md`, runbooks R3.

## Cierre

- [x] SC-248-DOC-01…03