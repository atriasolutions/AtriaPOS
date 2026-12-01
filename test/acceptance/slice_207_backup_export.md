# SLICE-207 — Export backup

## SC-207-01

```gherkin
Dado SQLite en disco
Cuando dueño exporta ZIP
Entonces manifest con sha256 del archivo
```

Tests: `pos_data_backup_test.dart`.