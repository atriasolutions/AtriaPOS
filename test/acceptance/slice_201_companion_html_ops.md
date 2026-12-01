# SLICE-201 — Operación companion_html

## SC-201-01 — Root por defecto

```gherkin
Cuando POS Windows sin COMPANION_WEB_ROOT
Entonces resuelve apps/companion_html con index.html
```

## SC-201-02 — Script

```gherkin
prepare-companion-html.ps1 verifica vendor zxing-wasm
```

## SC-201-03 — CI

```gherkin
ci-local no exige flutter build web para companion
```

Tests: `companion_lan_config` candidates, `companion_html_static_test`.

## Cierre

- [x] SC-201-01…03
- [x] [`slice_202_companion_html_pilot.md`](slice_202_companion_html_pilot.md)