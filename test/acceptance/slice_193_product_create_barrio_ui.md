# SLICE-193 — UI alta producto (perfil barrio)

RF-010, RF-100. Prerrequisito: SLICE-191/192.

## SC-193-UI-01 — Layout barrio

```gherkin
Dado tienda con barcodeRequired efectivo (preset negocio_barrio)
Cuando supervisor abre Nuevo producto
Entonces banner informativo, campo código de barras obligatorio y orden barcode antes que nombre
```

## SC-193-UI-02 — Validación local

```gherkin
Dado perfil barcode obligatorio
Cuando guarda sin código
Entonces mensaje "El código de barras es obligatorio en esta tienda"
```

## SC-193-UI-03 — Escáner en alta

```gherkin
Dado perfil barrio y escáner activo
Cuando llega lectura de código
Entonces rellena el campo y aviso de código leído
```

Tests: `product_create_ui_e2e_test.dart`.