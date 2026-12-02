# 32 — Revisión R10 · Piloto operación tienda

**Estado:** Gate R10 **cerrado** (223–228 ✅, 2026-12-02).  
**Prerrequisito:** R9 ✅ (210–222); `main` con DEC-026 y companion HTML (198–202).  
**Próximo programa (fuera R10):** R11 **cerrado** ([`34`](34-esbozo-revision-r11.md)). Cola núcleo [`33`](33-backlog-marco-nucleo.md); fiscal R3 [`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md).

**Gate:** [`32-gate-piloto-tienda-r10.md`](32-gate-piloto-tienda-r10.md).

## Objetivo

Llevar el POS **Windows** a una **jornada piloto reproducible** en tienda: venta DTE fake, companion, backup, rasgos R8/R9; evidencia **CERRADO** en alcance barrio v1 (DEC-074).

## Exclusiones

SII live, Kora, Transbank live, ERP, BLE obligatorio, instalador MSI formal (solo kit Release + runbooks).

```mermaid
flowchart LR
  s223[223_gate]
  s224[224_despliegue]
  s225[225_guia]
  s226[226_evidencia]
  s227[227_hw_opcional]
  s228[228_cierre]
  s223 --> s224 --> s225 --> s226 --> s227 --> s228
```

## Slices

| # | Slice | Capa | Entregable | DEC / RF | DoD |
|---|-------|------|------------|----------|-----|
| 223 | SLICE-223 | Docs | Gate + DEC-074 | DEC-074 | SC-223-DOC ✅ |
| 224 | SLICE-224 | Ops | Kit despliegue Windows | DEC-026 | SC-224-OPS ✅ |
| 225 | SLICE-225 | Docs | Guía jornada post-R9 | RF-030, RF-098, RF-104 | SC-225-DOC ✅ |
| 226 | SLICE-226 | Ops | Evidencia campo R10 | — | SC-226-PILOT ✅ |
| 227 | SLICE-227 | Ops | Ticket/HID piloto o N/A | RF-103, RF-105 | SC-227-* ✅ |
| 228 | SLICE-228 | Docs | Cierre gate R10 | — | SC-228-DOC ✅ |

Defectos P0/P1 del piloto: no ampliaron fiscal. R11 (229+) es programa de paridad caja/inventario (DEC-075), no hotfix R10.

## Runbooks

| Tema | Archivo |
|------|---------|
| Índice maestro | [`runbooks/tienda-piloto-indice.md`](../runbooks/tienda-piloto-indice.md) |
| Evidencia agregada | [`runbooks/tienda-piloto-evidencia.md`](../runbooks/tienda-piloto-evidencia.md) |
| Evidencia R10 | [`runbooks/r10-piloto-evidencia.md`](../runbooks/r10-piloto-evidencia.md) |
| Windows | [`runbooks/r9-platform-windows-pos.md`](../runbooks/r9-platform-windows-pos.md) |
| Companion LAN | [`runbooks/companion-lan-manual-pilot.md`](../runbooks/companion-lan-manual-pilot.md) |
| Periféricos R8 | [`runbooks/r8-ticket-backup-hid-pilot.md`](../runbooks/r8-ticket-backup-hid-pilot.md) |

## Referencias

- Plan entregas: [`10-plan-entregas.md`](10-plan-entregas.md) filas 223–228
- Acceptance gate: `test/acceptance/slice_223_gate_r10.md`