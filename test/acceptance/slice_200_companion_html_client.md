# SLICE-200 — Cliente companion_html

## SC-200-01 — Auto-pair

```gherkin
Dado URL /companion/?storeId&mode&pairingCode
Entonces POST pair y WebSocket activo sin botón Emparejar
```

## SC-200-02 — Foto

```gherkin
Dado sesión conectada
Entonces input capture=environment y CTA Fotografiar código
```

## SC-200-03 — Decode y envío (historial)

```gherkin
# Hasta slice 200: envío automático tras decode.
# Desde SLICE-234: envío armed — ver slice_234_companion_html_photo_ux.md SC-234-02.
Cuando la foto tiene un código
Entonces el operador confirma con «Enviar a la caja» antes del WS scan
```

## SC-200-04 — Manual

```gherkin
Cuando falla la lectura
Entonces campo escribir código y Enviar código
```

Tests: `apps/pos_app/test/companion_html_static_test.dart`, smoke runbook.

## Cierre

- [x] SC-200-01…04 (automatizado + piloto)
- [x] [`slice_202_companion_html_pilot.md`](slice_202_companion_html_pilot.md)