# DEC-080 — Código de barras en PDF etiquetas (SLICE-238)

**Estado:** aceptado  
**RF:** RF-092 ext.  
**Slice:** SLICE-238  
**Enmienda:** [DEC-051](DEC-051-pdf-etiquetas-qr.md)

## Decisión

- Misma grilla DEC-051 (A4, 3×5).
- Cada etiqueta exportable si tiene **QR** y/o **código de barras** en catálogo.
- Simbología: EAN-13 (13 dígitos), EAN-8 (8 dígitos), si no Code128 con el valor almacenado.
- Si hay ambos: barcode arriba, QR reducido debajo en la misma celda.
- `ProductResponse` en listado stock incluye `barcode` para exportación.

## Fuera de alcance

- Precio impreso en etiqueta, Code39 dedicado, plantillas ZPL.

## Consecuencias

- Tests `qr_labels_pdf_test.dart` SC-238-*; UI hint en stock de productos.