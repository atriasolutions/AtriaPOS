# Runbook — Plataforma Windows POS (DEC-026)

## Rol

`apps/pos_app` en **Windows 10/11** es el ejecutable de caja en tienda (R9).

## Build local (desarrollo)

Desde la raíz del repo, en PowerShell:

```powershell
cd apps\pos_app
flutter pub get
flutter test
flutter build windows --release
```

Salida: `apps\pos_app\build\windows\x64\runner\Release\pos_app.exe` (nombre puede variar según `pubspec`).

## Datos locales

- Base SQLite y fotos: carpeta de soporte de la app (misma convención que backup R8).
- Cifrado: `.atria_db_key` — ver [`r9-database-encryption.md`](r9-database-encryption.md).

## Companion (Android)

No instalar el POS en el celular para caja. Emparejar companion por QR desde Vender / ingreso — ver [`22-plan-companion-web.md`](../docs/22-plan-companion-web.md).

| Cliente | Cuándo usar |
|---------|-------------|
| `companion_html` | Piloto barrio (foto / escaneo HTTP LAN) |
| `scanner_companion` | APK escáner dedicado |

## Soporte y prioridad

- Defectos **P0/P1** de operación tienda: reproducir en **Windows** `pos_app` antes de cerrar.
- Issues solo en companion: etiquetar plataforma Android; no bloquean release Windows si la caja funciona sin companion.

## CI

`scripts/ci-local.ps1` ejecuta tests de `pos_app` en el host (no empaqueta instalador). Release retail es responsabilidad del despliegue en tienda (copia de `Release/` o instalador futuro).