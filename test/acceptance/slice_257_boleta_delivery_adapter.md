# SLICE-257 — BoletaDelivery adaptador

## SC-257-01

```gherkin
Dado BOLETA_DELIVERY=file
Entonces createBoletaDeliveryPort escribe línea JSONL por entrega
```

## SC-257-02

```gherkin
Dado BOLETA_DELIVERY=http y URL configurada
Entonces POST JSON con 200 exitoso
Y respuesta distinta de 2xx → VALIDACION en API
```

## SC-257-03

```gherkin
Dado PosComposition con DB en archivo
Entonces SaleService usa factory con ruta default boleta_delivery.jsonl en modo file
```

Tag tests: `boleta_delivery_factory_test.dart`.

## Cierre

- [x] SC-257-01…03