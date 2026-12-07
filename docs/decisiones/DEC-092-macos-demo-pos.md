# DEC-092 — Build demo macOS `pos_app` (no retail)

**Estado:** ✅ Aceptada (SLICE-271)  
**Fecha:** 2026-12-07  
**Contexto:** Demo interna para revisión en Mac; [DEC-026](DEC-026-plataforma-r9.md) mantiene **Windows** como caja canónica en tienda.

## Decisión

1. Permitir **kit demo** `flutter build macos --release` documentado en [`runbooks/r9-platform-macos-demo.md`](../../runbooks/r9-platform-macos-demo.md) y script [`scripts/prepare-pos-macos-demo.sh`](../../scripts/prepare-pos-macos-demo.sh).
2. **No** es plataforma de producto ni piloto tienda: sin paridad BLE central Windows, impresora ESC/POS ni soporte P0/P1 en Mac.
3. **Companion canónico** en demo: servidor LAN HTTP en macOS desktop (mismo puerto 8765); `companion_html` empaquetado en `Contents/Resources/`.
4. `flutter_blue_plus_windows` por defecto usa **stub** local (compila en macOS); PC caja Windows con BLE real usa `pubspec_overrides.yaml` (ejemplo en `apps/pos_app/pubspec_overrides.windows_ble.example.yaml`).
5. Artefactos `.app` / `dist/` fuera de git; sin notarización Apple en este slice.

## Consecuencias

- Sin cambio de contrato API público (doc 07).
- CI principal sigue en Linux/Windows tests; build macOS es manual o workflow opcional futuro.
- Siguiente producto sigue cola doc 33 (p. ej. Transbank live SLICE-270+).

## Referencias

- Enmienda operativa a impacto DEC-026 (retail = Windows).  
- Acceptance `test/acceptance/slice_271_macos_demo_build.md`.