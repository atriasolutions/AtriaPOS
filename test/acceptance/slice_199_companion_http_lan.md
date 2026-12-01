# SLICE-199 — Companion LAN HTTP default

## SC-199-01 — QR HTTP

```gherkin
Cuando COMPANION_LAN_TLS está desactivado y hay companion_html
Entonces launchUrl usa http:// y caInstallUrl es null
```

## SC-199-02 — Servidor LAN

```gherkin
Cuando el POS arranca companion sin TLS
Entonces escucha en bind configurado, sirve estáticos desde companion_html
```

## SC-199-03 — Bloqueo sin cliente

```gherkin
Cuando no hay index.html en el root servido
Entonces prepareCompanionQr bloquea QR (TLS o no)
```

Tests: `companion_qr_tls_test.dart`, `companion_pwa_root_test.dart`, `companion_lan_server_test.dart`.

## Cierre

- [x] SC-199-01…03 automatizados
- [x] Piloto celular: [`slice_202_companion_html_pilot.md`](slice_202_companion_html_pilot.md)