# Runbook — Plataforma Windows POS (DEC-026) + kit piloto R10

## Rol

`apps/pos_app` en **Windows 10/11** es el ejecutable de caja en tienda (R9). Gate R10 usa este runbook como kit de despliegue (SLICE-224).

## Checklist pre-vuelo (SC-224-OPS)

| # | Ítem | Hecho |
|---|------|-------|
| 1 | `scripts/ci-local.ps1` verde en la rama desplegada | ☐ |
| 2 | `flutter build windows --release` sin errores | ☐ |
| 3 | Regla firewall **TCP entrante 8765** (perfil Privada) | ☐ |
| 4 | IPv4 del PC anotada (`ipconfig`) | ☐ |
| 5 | Si solo USB tether: `COMPANION_LAN_HOST` definido (ver abajo) | ☐ |
| 6 | Celular en misma LAN o tether; companion HTML actualizado en build | ☐ |
| 7 | Sin commitear `.env`, certificados ni capturas con datos sensibles | ☐ |

## Build local

```powershell
cd apps\pos_app
flutter pub get
flutter test
flutter build windows --release
```

**BLE central (opcional):** el repo usa un stub de `flutter_blue_plus_windows` para compilar en macOS. En PC de caja Windows, copiar `pubspec_overrides.windows_ble.example.yaml` a `pubspec_overrides.yaml`, `flutter pub get` y volver a compilar.

Salida: `apps\pos_app\build\windows\x64\runner\Release\` (ejecutable del runner).

## Empaquetado para tienda (opcional)

Desde la raíz del repo:

```powershell
.\scripts\prepare-pos-windows-release.ps1
```

Genera `dist\AtriaPOS-Windows-YYYYMMDD\` con `LEAME-R10.txt`. Copiar la carpeta al PC de caja (USB o red); no sustituye backup R8.

## Firewall Windows (companion LAN)

1. **Firewall de Windows con seguridad avanzada** → Reglas de entrada → Nueva regla.
2. Puerto **TCP 8765** → Permitir conexión → perfil **Privado** (típico en Wi‑Fi tienda / USB tether).
3. Probar desde el celular: `http://{IP-PC}:8765/health` (JSON OK).

Si el QR no abre en el celular, ver [`companion-lan-manual-pilot.md`](companion-lan-manual-pilot.md) § USB tether.

## `COMPANION_LAN_HOST` (USB sin Wi‑Fi)

Cuando el PC solo llega a Internet vía tethering del mismo celular:

1. `ipconfig` → IPv4 del adaptador USB (ej. `192.168.42.129`).
2. Arrancar POS con define:

```powershell
cd apps\pos_app\build\windows\x64\runner\Release
.\pos_app.exe
# Desarrollo / debug con define:
# flutter run -d windows --dart-define=COMPANION_LAN_HOST=192.168.42.129
```

En Release empaquetado, reconstruir con `--dart-define=COMPANION_LAN_HOST=...` si la IP del tether es estable; o usar Wi‑Fi LAN compartida.

## Datos locales

- Base SQLite y fotos: carpeta de soporte de la app.
- Cifrado: `.atria_db_key` — ver [`r9-database-encryption.md`](r9-database-encryption.md).

## Companion (Android)

No instalar el POS en el celular para caja. Emparejar companion por QR — [`companion-lan-manual-pilot.md`](companion-lan-manual-pilot.md).

| Cliente | Cuándo usar |
|---------|-------------|
| `companion_html` | Piloto barrio (foto / escaneo HTTP LAN) |
| `scanner_companion` | APK escáner dedicado (opcional) |

## Soporte y prioridad

- Defectos **P0/P1** de operación tienda: reproducir en **Windows** `pos_app` antes de cerrar.
- Issues solo en companion: etiquetar plataforma Android; no bloquean release Windows si la caja funciona sin companion.

## CI

`scripts/ci-local.ps1` ejecuta tests de `pos_app` en el host (no empaqueta instalador). El kit R10 es responsabilidad de despliegue en tienda.