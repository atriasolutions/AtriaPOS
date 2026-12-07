#!/usr/bin/env bash
# SC-271 — Kit demo macOS (DEC-092). Ejecutar solo en macOS con Flutter + Xcode.
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Este script debe ejecutarse en macOS (para generar pos_app.app)." >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT/apps/pos_app"
STAMP="$(date +%Y%m%d)"
DEST_NAME="AtriaPOS-macOS-${STAMP}"
DEST="$ROOT/dist/${DEST_NAME}"
APP_BUNDLE="$APP_DIR/build/macos/Build/Products/Release/pos_app.app"
COMPANION_SRC="$ROOT/apps/companion_html"

cd "$APP_DIR"
flutter pub get
flutter test
flutter build macos --release

if [[ ! -d "$APP_BUNDLE" ]]; then
  echo "No se encontró: $APP_BUNDLE" >&2
  exit 1
fi

RESOURCES="${APP_BUNDLE}/Contents/Resources/companion_html"
rm -rf "$RESOURCES"
mkdir -p "$(dirname "$RESOURCES")"
cp -R "$COMPANION_SRC" "$RESOURCES"

mkdir -p "$ROOT/dist"
rm -rf "$DEST"
mkdir -p "$DEST"
cp -R "$APP_BUNDLE" "$DEST/"
cp -R "$COMPANION_SRC" "$DEST/companion_html"

cat > "$DEST/LEAME-DEMO.txt" <<'EOF'
Atria POS — demo macOS (SLICE-271)
==================================
1. Abrir pos_app.app (clic derecho → Abrir si Gatekeeper bloquea).
2. Permitir conexiones entrantes en firewall (puerto 8765).
3. Login demo: usr_cajero / PIN 2468 (tienda demo).
4. Celular misma Wi-Fi: http://{IP-Mac}:8765/companion/
5. No usar para caja en tienda; plataforma canónica = Windows.
EOF

ZIP_PATH="$ROOT/dist/${DEST_NAME}.zip"
rm -f "$ZIP_PATH"
ditto -c -k --sequesterRsrc --keepParent "$DEST" "$ZIP_PATH"

echo "Kit listo: $DEST"
echo "ZIP: $ZIP_PATH"