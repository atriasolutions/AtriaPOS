# Piloto R8 — Ticket, backup, HID

## Estado R10 (SLICE-227)

| Ámbito | Estado R10 | Nota |
|--------|------------|------|
| Backup export/restore | **Validado en jornada R10** | Tests SC-207/208; sin hardware extra |
| Ticket impresora ESC/POS | **N/A** | Sin impresora térmica en cierre gate R10 (2026-12-02) |
| Cuña HID Vender | **N/A** | Sin cuña en cierre gate R10 |

Declaración **N/A** firmada en [`test/acceptance/slice_227_perifericos_na.md`](../test/acceptance/slice_227_perifericos_na.md). Código RF-103/105 permanece en `main` para piloto futuro con hardware.

## Piloto futuro (cuando haya hardware)

**Estado código:** listo en repo (slices 204–209).

1. `receiptPrintEnabled` en configuración tienda.
2. Terminal: cobro → comprobante en archivo o impresora TCP `:9100`.
3. Dueño: export backup → restaurar en carpeta de prueba (no producción).
4. Cuña HID en campo búsqueda Vender.