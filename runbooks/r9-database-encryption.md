# Runbook — Cifrado base SQLite (SLICE-213)

## Qué hace el POS

- Archivo canónico: `atria_pos.sqlite` (o legado `pos_barrio.sqlite`) en el directorio de soporte de la app.
- Cifrado en reposo con **SQLite3MultipleCiphers** (`sqlite3mc` vía hooks de `package:sqlite3`).
- Clave de 32 bytes en **`.atria_db_key`** en el mismo directorio que la base (no va en el ZIP de respaldo).

## Operación

1. **Primera ejecución post-213:** si la base existía sin cifrar, se ejecuta `PRAGMA rekey` al abrir (migración automática).
2. **Respaldo (R8):** el ZIP contiene el archivo SQLite **tal como está en disco** (cifrado). El manifest v2 incluye `databaseEncrypted: true`.
3. **Restaurar:** reemplaza `atria_pos.sqlite`. La clave local **`.atria_db_key` debe seguir en el equipo** (misma carpeta). Sin clave, la base no abre.
4. **Nuevo equipo:** restaurar ZIP + copiar manualmente `.atria_db_key` del respaldo de carpeta (procedimiento futuro: export de clave por dueño; fuera de alcance R9).

## Build desarrollador (Windows)

- Requiere Dart SDK con hooks y `flutter pub get` en `apps/pos_app` y `packages/adapters`.
- Tras cambiar hooks, reconstruir app Windows (`flutter build windows` o run).

## Diagnóstico

- API adapters: `posDatabaseEncryptionAvailable()` → `true` si el binario enlazado incluye sqlite3mc.
- Cabecera legible `SQLite format 3` en el archivo ⇒ **sin cifrar** (migración pendiente o BD de prueba con `enableEncryption: false`).

## Seguridad

- No commitear `.atria_db_key`, `.env` ni copias de `atria_pos.sqlite` con datos reales.