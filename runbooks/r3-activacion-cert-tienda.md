# R3 — Activación certificado SII en tienda (post-R10)

**Slice:** SLICE-245 · **RF:** RF-003 · **DEC:** DEC-082.  
**Prerrequisitos:** Piloto R10 con DTE fake cerrado; cola DTE operativa (SLICE-243); modos gateway documentados [`r3-dte-gateway-modos.md`](r3-dte-gateway-modos.md).

**No incluir** en git: `.pfx`, claves, capturas con RUT/datos sensibles, rutas con secretos.

## Cuándo usar este runbook

Pasar de **jornada demo** (`SII_GATEWAY=fake`) a **emisión en ambiente certificación** (`live` + `SII_AMBIENTE=cert`) en el PC caja Windows.

No sustituye [`sii-cert.md`](sii-cert.md) ni [`sii-piloto-indice.md`](sii-piloto-indice.md); los ordena para operación en tienda.

## Orden (checklist SC-245-OPS)

| # | Paso | OK |
|---|------|-----|
| 1 | R10 evidencia revisada — venta fake, backup, companion OK | ☐ |
| 2 | Gate 0 actualizado o vigente — [`docs/gate0-slice8b-piloto.md`](../docs/gate0-slice8b-piloto.md) | ☐ |
| 3 | Artefactos en carpeta local segura (fuera repo): `.pfx`, CAF tipo 39, folios cert | ☐ |
| 4 | Backup ZIP de SQLite **antes** del cambio de gateway | ☐ |
| 5 | POS en `fake` — cierre turno o ventana sin ventas a medias | ☐ |
| 6 | Configurar `dart-define` según Fase B en [`sii-cert.md`](sii-cert.md) (`SII_GATEWAY=live`, `cert`, rutas absolutas) | ☐ |
| 7 | Arrancar app; **Opciones → Certificado SII** — estado **Válido** (supervisor/dueño) | ☐ |
| 8 | Abrir turno; **una venta de prueba** → `Emitida` + folio | ☐ |
| 9 | Copiar `sale_id` en diálogo post-cobro; registrar en [`sii-cert-pilot-evidence.md`](sii-cert-pilot-evidence.md) (local) | ☐ |
| 10 | Verificar folio en portal certificación SII (captura fuera del repo) | ☐ |
| 11 | Probar cola: cortar red o escenario timeout → `Pendiente`; reintentar desde **Cola DTE** o reanudar app (DEC-083) | ☐ |
| 12 | **Rollback** a `fake` documentado para volver a demos | ☐ |

## Comando ejemplo (Windows)

Sustituir rutas y valores; **no** pegar claves en chat ni commits.

```powershell
flutter run -d windows `
  --dart-define=SII_GATEWAY=live `
  --dart-define=SII_AMBIENTE=cert `
  --dart-define=SII_CERT_PATH=C:\Atria\secure\emisor.pfx `
  --dart-define=SII_CERT_PASSWORD=<solo_en_terminal_local> `
  --dart-define=SII_CAF_PATH=C:\Atria\secure\caf39.xml `
  --dart-define=SII_RUT_EMISOR=<RUT-dv> `
  --dart-define=SII_RAZON_SOCIAL="Razon social tienda" `
  --dart-define=SII_GIRO="Giros"
```

Kit Release: equivalente con script de despliegue local que inyecte `dart-define` al build (sin script en repo con secretos).

## Rollback a piloto fake

1. Cerrar app.
2. Relanzar **sin** `SII_GATEWAY=live` (default `fake`).
3. Comprobar venta demo y companion según [`r10-jornada-piloto.md`](r10-jornada-piloto.md).
4. Conservar `dte_queue` si hay pendientes productivos (ver [`sii-cert.md`](sii-cert.md) Rollback).

## Referencias

| Tema | Archivo |
|------|---------|
| Modos gateway | [`r3-dte-gateway-modos.md`](r3-dte-gateway-modos.md) |
| Variables SII | [`sii-cert.md`](sii-cert.md) |
| Índice piloto | [`sii-piloto-indice.md`](sii-piloto-indice.md) |
| Índice tienda | [`tienda-piloto-indice.md`](tienda-piloto-indice.md) |
| API certificado | doc 07 API-010 |