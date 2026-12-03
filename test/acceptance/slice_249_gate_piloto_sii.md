# SLICE-249 — Gate R13 piloto SII cert

## SC-249-DOC-01

```gherkin
Dado R3 cerrado y runbooks de activación existentes
Entonces slices 249–254 definidos en doc 10 y plan 38-plan-piloto-sii-cert
```

## SC-249-DOC-02

```gherkin
Dado DEC-086
Entonces piloto solo ambiente certificación
Y producción SII y secretos en repo quedan fuera
```

## SC-249-DOC-03

```gherkin
Dado exclusiones gate 38
Entonces Kora emisor obligatorio y SMTP/WhatsApp real quedan fuera
```

## SC-249-DOC-04

```gherkin
Dado SLICE-249
Entonces no hay código producto fiscal 250+ en el commit de apertura
```

Evidencia: `docs/38-plan-piloto-sii-cert.md`, `docs/38-gate-piloto-sii-cert.md`, `docs/decisiones/DEC-086-piloto-sii-cert.md`.

## Cierre

- [x] SC-249-DOC-01…04