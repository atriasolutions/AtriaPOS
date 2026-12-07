# Runbook — Demo macOS `pos_app` (DEC-092)

## Rol

Build **interno** para probar Atria POS en **Mac** (demo). **No** reemplaza Windows en tienda ([DEC-026](../docs/decisiones/DEC-026-plataforma-r9.md)).

## Requisitos

| Ítem | Versión mínima |
|------|----------------|
| macOS | 12+ |
| Xcode | Command Line Tools + Xcode (Flutter doctor verde en macOS) |
| Flutter | Stable (misma major que repo, ver `AGENTS.md`) |
| Red | Wi‑Fi para companion opcional en celular |

## Generar kit (quien tenga Mac)

Desde la **raíz del repo**:

```bash
chmod +x scripts/prepare-pos-macos-demo.sh
./scripts/prepare-pos-macos-demo.sh
```

Salida: `dist/AtriaPOS-macOS-YYYYMMDD/` con `pos_app.app`, `companion_html/` y `LEAME-DEMO.txt`. Opcional: `AtriaPOS-macOS-YYYYMMDD.zip` junto a la carpeta.

Enviar el **ZIP** por canal interno (no subir a git).

## Quien recibe el kit (prueba rápida)

1. Descomprimir y abrir `pos_app.app`. Si macOS bloquea: **clic derecho → Abrir** (app sin notarizar).
2. Permitir **firewall** si pide acceso entrante (puerto **8765**).
3. Iniciar sesión con usuario demo del seed (`usr_cajero` / `usr_supervisor` / `usr_dueno`; PIN **2468** — `PosComposition.demoPin`).
4. Companion en celular (misma red): `http://{IP-del-Mac}:8765/companion/` o QR desde Opciones en el POS.

## Build manual (sin script)

```bash
cd apps/pos_app
flutter pub get
flutter test
flutter build macos --release
```

Copiar `apps/companion_html` a `build/macos/Build/Products/Release/pos_app.app/Contents/Resources/companion_html`.

## BLE en Windows vs stub macOS

- Repo por defecto: `flutter_blue_plus_windows` **stub** (compila en Mac).
- **Caja Windows** con BLE central: copiar `pubspec_overrides.windows_ble.example.yaml` → `pubspec_overrides.yaml` y `flutter pub get` (ver runbook Windows).

## Fuera de alcance

Notarización Apple, Mac en tienda retail, Transbank live, SII prod en este kit.