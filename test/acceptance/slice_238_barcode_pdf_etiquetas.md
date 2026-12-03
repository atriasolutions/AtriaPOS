# SLICE-238 — Barcode en PDF etiquetas

RF-092 ext. Gate R12 (abierto).

## SC-238-01 — Solo barcode

```gherkin
Dado producto con barcode y sin QR
Cuando exporta PDF
Entonces genera etiqueta con código de barras legible
```

## SC-238-02 — QR + barcode

```gherkin
Dado producto con ambos
Entonces una celda con barcode y QR (grilla DEC-051)
```

## SC-238-03 — Sin datos

```gherkin
Dado selección sin QR ni barcode
Cuando exporta
Entonces aviso en UI y PDF vacío informativo
```

## SC-238-04 — Listado incluye barcode

```gherkin
Dado listStoreProducts
Entonces ProductResponse.barcode para exportación
```

Tests: `qr_labels_pdf_test.dart` SC-081-01, SC-238-01…03.

## Cierre

- [x] SC-238-01…04