# SLICE-209 — HID cuña

## SC-209-UI-01

```gherkin
Dado Vender con foco HID
Cuando escaneo código + Enter
Entonces busca y agrega como companion
```

## SC-209-02 dedup

```gherkin
Dos lecturas iguales en <500ms
Entonces solo una búsqueda
```

Tests: `hid_scan_capture_test.dart`, `sale_hid_scan_e2e_test.dart`.