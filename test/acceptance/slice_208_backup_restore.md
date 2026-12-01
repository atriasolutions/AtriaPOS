# SLICE-208 — Restore backup

## SC-208-01

```gherkin
Dado ZIP válido
Cuando restore con confirmación RESTAURAR
Entonces reemplaza base y deja copia .pre-restore
```

Tests: `pos_data_backup_test.dart`.