# R3 — Modos `SII_GATEWAY` (tienda y CI)

**Slice:** SLICE-244 · **DEC:** DEC-082.  
**Detalle certificación:** [`sii-cert.md`](sii-cert.md) · **Piloto SII:** [`sii-piloto-indice.md`](sii-piloto-indice.md).

## Tabla de modos

| `SII_GATEWAY` | Uso | Red SII | Certificado |
|---------------|-----|---------|-------------|
| `fake` | Piloto R10, demos, CI default | No | No |
| `replay` | Pruebas cert/escenarios sin red | No (fixtures) | PEM/PFX local fuera del repo |
| `live` | Certificación o producción acordada | Sí | Obligatorio + CAF |

## Arranque POS Windows (referencia)

```powershell
# Demo / piloto tienda (default)
flutter run -d windows

# Simular emisión con cert válido (desarrollo)
flutter run -d windows --dart-define=SII_GATEWAY=replay --dart-define=SII_REPLAY_SCENARIO=success

# Certificación SII (checklist tienda: runbooks/r3-activacion-cert-tienda.md)
flutter run -d windows --dart-define=SII_GATEWAY=live --dart-define=SII_AMBIENTE=cert ...
```

## CI local / GitHub Actions

- `packages/adapters`: `SC-244-01/02` en `dte_gateway_factory_test.dart` (modo `replay` vía factory, sin `dart-define`).
- Suite completa: `scripts/ci-local.ps1` y workflow `.github/workflows/ci.yml`.

## Rollback

Volver a `fake` o omitir `dart-define` antes de jornadas de demo sin certificado.