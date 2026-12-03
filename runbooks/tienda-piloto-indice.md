# Índice — tienda piloto (ruta operativa unificada)

**Programa activo:** **R10** piloto operación tienda — [`docs/32-plan-revision-piloto-r10.md`](../docs/32-plan-revision-piloto-r10.md).

Evidencia agregada: [`tienda-piloto-evidencia.md`](tienda-piloto-evidencia.md). Evidencia R10: [`r10-piloto-evidencia.md`](r10-piloto-evidencia.md).

**Repo canónico:** [atriasolutions/AtriaPOS](https://github.com/atriasolutions/AtriaPOS).

**Plataforma caja (DEC-026):** Windows `pos_app`. Escaneo: **companion LAN HTTP+foto** (slices 198–202); BLE **opcional** (DEC-074, SLICE-50).

## 1. Pre-requisitos

- [`scripts/ci-local.ps1`](../scripts/ci-local.ps1) verde en el commit desplegado
- Kit Windows: [`r9-platform-windows-pos.md`](r9-platform-windows-pos.md) + script `prepare-pos-windows-release.ps1`
- Sin commitear secretos, certificados ni capturas sensibles

## 2. Jornada piloto R10 (obligatoria para gate)

Guía paso a paso (venta, companion, backup, R9 smoke): [`r10-jornada-piloto.md`](r10-jornada-piloto.md).

Companion detallado: [`companion-lan-manual-pilot.md`](companion-lan-manual-pilot.md) (piloto HTTP+foto **CERRADO** 2026-12-01 en slice 202).

## 3. Demo tienda — DTE fake/replay

Modo por defecto (`FakeDteGateway` / sin `SII_GATEWAY=live`). Tabla R3: [`r3-dte-gateway-modos.md`](r3-dte-gateway-modos.md).

1. Alta de tienda y dueño si DB vacía
2. Login cajero → abrir turno
3. Venta, cobro, stock, cierre (ver jornada R10)

Referencia automatizada: `apps/pos_app/test/sale_flow_e2e_test.dart` (SC-060-01).

## 4. Piloto escáner BLE (opcional, no bloquea CERRADO R10)

Índice legacy: [`ble-piloto-indice.md`](ble-piloto-indice.md). Solo si el negocio exige BLE además de companion LAN.

## 4b. Complementos R14 (opcional)

Índice: [`r14-complementos-tienda-indice.md`](r14-complementos-tienda-indice.md). Default `noop`; no bloquea piloto R10.

## 5. Piloto certificación SII (programa R13)

Índice maestro: [`r13-piloto-sii-cert-indice.md`](r13-piloto-sii-cert-indice.md). Atajos: [`sii-piloto-indice.md`](sii-piloto-indice.md). **Activación en caja:** [`r3-activacion-cert-tienda.md`](r3-activacion-cert-tienda.md). **Producción SII** fuera de DEC-086.

## 6. Periféricos ticket / HID (opcional slice 227)

[`r8-ticket-backup-hid-pilot.md`](r8-ticket-backup-hid-pilot.md) — con hardware o **N/A**.

## 7. Cierre tienda piloto

- SLICE-53: demo fake histórica ✅
- SLICE-202: companion HTML ✅
- **R10:** completar [`r10-piloto-evidencia.md`](r10-piloto-evidencia.md) → cierre SLICE-228
- Criterio **CERRADO** agregado: DEC-074 (sin BLE obligatorio)