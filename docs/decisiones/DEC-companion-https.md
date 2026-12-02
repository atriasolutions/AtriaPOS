# DEC-059 — Companion LAN en HTTPS local

**Estado:** ✅ Decidido (2026-11-25) · **Enmienda SLICE-198** (2026-12-01)  
**Prioridad:** P0  
**Slices:** 109, 198–199  
**Enmienda original:** sustituye el transporte HTTP de DEC-056 para el companion. El puerto fijo sigue en **8765**.

## Decisión (vigente desde SLICE-198)

- Por defecto el companion escucha **HTTP** en la red local (`COMPANION_LAN_TLS` opt-in).
- El cliente por defecto es **`apps/companion_html`** (foto nativa del SO); no requiere CA ni permiso de cámara del navegador.
- **HTTPS + CA** siguen disponibles para la PWA Flutter legacy (`getUserMedia`) y pruebas con `COMPANION_LAN_TLS=true`.

## Decisión histórica (SLICE-109)

- HTTPS, CA instalable y certificado por IP (vigente solo en modo TLS).

## Alternativas descartadas

- Exigir HTTPS/CA para el escáner por foto (fricción innecesaria en LAN).
- App Android nativa en lugar del cliente web (queda complemento APK).

## Impacto

`CompanionLanServer`, `companion_lan_config.dart`, `companion_html`, runbook piloto; CA solo en modo TLS.

---

# DEC-060 — Enlace corto del QR

**Estado:** ✅ Decidido (2026-11-25)  
**Prioridad:** P0  
**Slices:** 107

## Decisión

- El QR lleva un enlace corto: `{http|https}://{ip}:8765/c/{codigo}` según `COMPANION_LAN_TLS`.
- `GET /c/{codigo}` resuelve tienda, modo y código de emparejamiento y abre la PWA.
- Se deja de armar la query larga (`storeId`, `mode`, `pairingCode`) en el QR.

## Alternativas descartadas

- Mantener la URL completa y copiarla a mano cuando el lector la corta.

## Impacto

`companion_lan_server.dart`, `companion_qr_panel.dart`, contrato en doc 07 al implementar el slice.

---

# DEC-061 — Foto nativa + manual; cámara navegador opcional

**Estado:** ✅ Decidido (2026-11-25) · **Enmienda SLICE-198**  
**Prioridad:** P0  
**Slices:** 108, 110, 200, **234** (enmienda envío foto)

## Decisión (vigente)

- Al abrir `/companion/?…` el cliente **empareja solo** (SLICE-108).
- Camino feliz: **Fotografiar código** vía `<input type=file capture=environment>` (cámara del sistema); decodificación en el celular.
- Tras leer código(s) en la foto: **vista previa**, texto de estado y **confirmación** con «Enviar a la caja» (armed, alineado DEC-065); sin WS hasta confirmar (SLICE-234).
- Si la foto no se lee: mensaje + «Otra foto», o **escribir el código** + Enviar.
- La cámara del navegador (`getUserMedia`) solo aplica a `companion_web` con HTTPS; no es requisito.

## Alternativas descartadas

- Bloquear la tanda hasta éxito con visor live del navegador.

## Impacto

`apps/companion_html` (default), `apps/companion_web` (legacy HTTPS).

---

# DEC-062 — USB y Wi-Fi, misma IP activa

**Estado:** ✅ Decidido (2026-11-25)  
**Prioridad:** P1  
**Slices:** 109, 112

## Decisión

- USB tethering y Wi-Fi usan el mismo mecanismo.
- El POS elige la IPv4 del enlace activo (RNDIS/USB o Wi-Fi) y esa dirección va en el QR.
- Puerto fijo **8765**.

## Alternativas descartadas

- Soportar solo el cable USB en esta tanda.

## Impacto

`companion_lan_config.dart`. Fuera de alcance: tributario y backlog de caja (efectivo, promociones, fiado, impresora, respaldo).
