# Guía jornada piloto R10 (Windows + companion + R8/R9)

**Slice:** 225 · **DEC:** DEC-074, DEC-026  
**Evidencia:** [`r10-piloto-evidencia.md`](r10-piloto-evidencia.md)

Una jornada tipo en tienda (DTE fake). Sin secretos ni capturas con datos sensibles en git.

## Antes de abrir caja

1. Completar checklist [`r9-platform-windows-pos.md`](r9-platform-windows-pos.md) (SLICE-224).
2. Arrancar `pos_app.exe` (kit Release o build local).
3. Verificar `/health` en `http://{IP-PC}:8765/health` desde el celular.

## Secuencia (orden sugerido)

| Paso | Acción | RF / slice | OK |
|------|--------|------------|-----|
| 1 | Bootstrap o login; DB vacía → crear tienda dueño | RF-001 | ☐ |
| 2 | Abrir turno (cajero) | RF-040 | ☐ |
| 3 | Venta por búsqueda teclado | RF-030 | ☐ |
| 4 | Companion **VENDER**: QR → foto o código manual → producto en carrito | RF-098, 202 | ☐ |
| 5 | (Opcional) Alta/edición SKU con **foto** en ficha | RF-108, 216–217 | ☐ |
| 6 | (Opcional) Ingreso con **lote/caducidad** → venta consume **FEFO** | RF-085, 219–220 | ☐ |
| 7 | Cobro efectivo; boleta **fake** sin error bloqueante | RF-050 fake | ☐ |
| 8 | Dueño: **export backup** ZIP | RF-104, 207 | ☐ |
| 9 | Restore en **carpeta de prueba** (no sobre producción) | RF-104, 208 | ☐ |
| 10 | Cierre turno / reporte del día | RF-041, RF-060 | ☐ |

## Companion (flujos B/C opcionales mismo día)

| Modo QR | Cuándo | Runbook |
|---------|--------|---------|
| `RECEIPT_SCAN` | Tras iniciar sesión ingreso | [`companion-lan-manual-pilot.md`](companion-lan-manual-pilot.md) § B |
| `COUNT_SCAN` | Conteo inventario | Mismo runbook § C |

## Periféricos (slice 227)

- **Ticket / HID:** solo si hay hardware — [`r8-ticket-backup-hid-pilot.md`](r8-ticket-backup-hid-pilot.md).
- Si no hay impresora ni cuña: declarar **N/A** en evidencia 227.

## Anotaciones (sin PII en repo)

En [`r10-piloto-evidencia.md`](r10-piloto-evidencia.md): fecha, commit `main`, red (WiFi / USB), incidencias, pasos omitidos.