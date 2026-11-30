# SLICE-191 — Override `barcodeRequired` y validación alta producto

DEC-073. Prerrequisito: SLICE-190.

## SC-191-01 — Resolver expone feature

```gherkin
Dado override barcodeRequired true
Cuando resuelvo plantilla efectiva
Entonces effectiveFeatures incluye barcodeRequiredCatalog
```

## SC-191-02 — Create sin barcode con flag

```gherkin
Dado tienda con barcodeRequired efectivo
Cuando supervisor crea producto sin barcode
Entonces VALIDACION
```

## SC-191-03 — Create sin flag

```gherkin
Dado tienda sin override barcodeRequired
Cuando supervisor crea producto sin barcode
Entonces producto creado
```

## SC-191-04 — PATCH dueño persiste override

```gherkin
Dado dueño
Cuando PATCH barcodeRequired true
Entonces GET overrides refleja valor y feature efectiva
```

Tests: `store_operational_config_resolver_test`, `create_product_test`, `store_operational_config_api_test`.