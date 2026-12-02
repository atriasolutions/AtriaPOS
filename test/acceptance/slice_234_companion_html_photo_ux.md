# SLICE-234 — Companion HTML: preview y envío confirmado (foto)

RF-098. Cliente: `apps/companion_html`.

## SC-234-01 — Vista previa

```gherkin
Cuando el operador toma o elige una foto
Entonces se muestra miniatura (#photo_preview) antes de enviar al POS
```

## SC-234-02 — Envío armed

```gherkin
Dado la foto decodifica un solo código
Entonces se muestra el valor y el botón «Enviar a la caja»
Y no se envía WS scan hasta pulsar ese botón
```

## SC-234-03 — Fallo de lectura

```gherkin
Dado la foto no decodifica códigos
Entonces mensaje claro y botón «Otra foto»
Y no se envía WS scan
```

## SC-234-04 — Varios códigos

```gherkin
Dado la foto tiene varios códigos
Entonces chips para elegir y confirmación con «Enviar a la caja»
```

## SC-234-DOC — Documentación

```gherkin
Dado slice 234 cerrado
Entonces DEC-061 enmendada, doc 07 y doc 10 actualizados
```

Tests: `apps/pos_app/test/companion_html_static_test.dart` (SC-234-01/02). Piloto manual opcional (misma red que slice 202).

## Cierre

- [x] SC-234-01…04
- [x] SC-234-DOC