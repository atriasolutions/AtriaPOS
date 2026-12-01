# companion_html

Cliente web estático para escanear códigos en la caja por Wi‑Fi (HTTP, sin CA).

- Servido por el POS en `/companion/`.
- QR: `http://{IP}:8765/c/{código}` → auto-pair → **Fotografiar código**.
- Vendor: `zxing-wasm` en `vendor/` (ejecutar `npm install` o `scripts/prepare-companion-html.ps1`).

Legacy PWA Flutter: `apps/companion_web` con `COMPANION_LAN_TLS=true`.