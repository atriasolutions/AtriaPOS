# SLICE-247 — Envío boleta correo/WhatsApp (stub)

## SC-247-01

```gherkin
Dado venta con DTE EMITIDA y destino correo válido
Entonces BoletaDeliveryPort recibe solicitud con folio
```

## SC-247-02

```gherkin
Dado venta PENDIENTE_DTE
Entonces envío rechaza con VALIDACION
```

## SC-247-UI-01

```gherkin
Dado cobro con DTE emitida
Entonces diálogo post-venta ofrece envío y confirma stub
```

## Cierre

- [x] SC-247-01 / 02 / API / UI
- [x] doc 07 + OpenAPI
- [x] DEC-085