# Evidencia — tienda piloto (agregada)

Checklist de alto nivel. Detalle técnico en evidencias hijas (no commitear capturas sensibles).

Índice operativo: [`tienda-piloto-indice.md`](tienda-piloto-indice.md). **R10:** [`r10-piloto-evidencia.md`](r10-piloto-evidencia.md).

## Estado del documento

| Estado | Significado |
|--------|-------------|
| PREPARADO | Índice maestro leído; demo fake probada o en curso |
| PARCIAL | Falta alguna evidencia hija legacy (p. ej. BLE si negocio lo exige fuera DEC-074) |
| CERRADO | Demo fake + criterio DEC-074 (companion LAN; BLE no obligatorio) |

Estado actual: **CERRADO** — gate R10 SLICE-228 (DEC-074, 2026-12-02).

## Pre-vuelo tienda

| Ítem | Hecho |
|------|-------|
| `scripts/ci-local.ps1` — core/adapters/openapi verdes | ☑ |
| `pos_app` suite completa | ☐ (8 e2e rojos documentados en R10; backlog) |
| Tienda y usuarios de prueba configurados | ☑ |
| [`tienda-piloto-indice.md`](tienda-piloto-indice.md) leído | ☑ |

## Demo fake (obligatoria)

| Ítem | Hecho |
|------|-------|
| Turno → venta → cierre (o flujo acordado) | ☑ |
| DTE fake/replay sin error bloqueante | ☑ |
| Fecha / operador anotados | ☑ |

| Campo | Valor |
|-------|-------|
| Fecha demo | 2026-11-24 (SLICE-53); revalidación R10 2026-12-02 |
| Operador | Rol piloto (sin nombre en git) |
| Notas | Cierre global vía DEC-074; companion HTML CERRADO (202) |

## Evidencias hijas

| Piloto | Runbook / acceptance | Estado hijo |
|--------|----------------------|-------------|
| R10 barrio v1 | [`r10-piloto-evidencia.md`](r10-piloto-evidencia.md) | **CERRADO** |
| Companion LAN | `slice_202_companion_html_pilot.md` | **CERRADO** |
| BLE SC-011-BLE-01 | [`ble-scanner-pilot-evidence.md`](ble-scanner-pilot-evidence.md) | **Opcional** (DEC-074) |
| SII SC-080-03 | [`sii-cert-pilot-evidence.md`](sii-cert-pilot-evidence.md) | **CERRADO** (SLICE-37; no fiscal live en R10) |
| Ticket / HID R8 | `slice_227_perifericos_na.md` | **N/A** R10 |

**Producción fiscal** solo con fila SII en operación live acordada. **BLE** no bloquea este CERRADO.