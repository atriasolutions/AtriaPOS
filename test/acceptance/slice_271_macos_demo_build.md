# SLICE-271 — Kit demo macOS `pos_app`

## SC-271-BUILD-01

```gherkin
Dado scripts/prepare-pos-macos-demo.sh y runbook r9-platform-macos-demo
Cuando se ejecuta en macOS con Xcode y Flutter stable
Entonces flutter build macos --release produce pos_app.app empaquetado en dist/
```

## SC-271-DEMO-01

```gherkin
Dado pos_app en macOS
Entonces el servidor companion LAN puede arrancar (Windows o macOS desktop)
Y companion_html se resuelve en Contents/Resources/companion_html del .app
```

## SC-271-DOC-01

```gherkin
Dado DEC-026 y DEC-092
Entonces Windows sigue siendo plataforma canónica de caja en tienda
Y macOS queda solo como demo documentada
```

Evidencia: `docs/decisiones/DEC-092-macos-demo-pos.md`, `apps/pos_app/lib/config/companion_lan_config.dart`, `runbooks/r9-platform-macos-demo.md`.

## Cierre

- [x] SC-271-BUILD-01…DOC-01