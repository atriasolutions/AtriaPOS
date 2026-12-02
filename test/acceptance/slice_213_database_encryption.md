# SLICE-213 — Cifrado base SQLite (adapters)

**RF:** RF-107 · **RNF:** RNF-012 · **DEC:** DEC-018  
**Estado:** Cerrado

## Criterios

| ID | Entonces |
|----|----------|
| SC-213-01 | `openPosDatabaseFile` crea base sin cabecera `SQLite format 3` en claro; clave en `.atria_db_key` |
| SC-213-02 | Base legada sin cifrar migra con `PRAGMA hexrekey` al primer acceso cifrado |
| SC-213-03 | Export backup manifest v2 con `databaseEncrypted: true` cuando aplica |

## Evidencia

- `packages/adapters/test/pos_database_encryption_test.dart`
- `apps/pos_app/test/backup/pos_data_backup_test.dart` (SC-213-03)
- Runbook: `runbooks/r9-database-encryption.md`

## Build

Hooks `sqlite3: source: sqlite3mc` en `packages/adapters` y `apps/pos_app`.