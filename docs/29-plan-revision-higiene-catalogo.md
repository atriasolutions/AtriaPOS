# 29 — Revisión R9 · Higiene, catálogo P2 y plataforma

**Estado:** R9 cerrado (210–222). **R10 piloto tienda:** cerrado (223–228 ✅) — [`32-plan-revision-piloto-r10.md`](32-plan-revision-piloto-r10.md).  
**Próximo programa:** cola núcleo [`33`](33-backlog-marco-nucleo.md) (PLU, margen, e2e `pos_app`); fiscal R3 [`20b`](20b-esbozo-revision-3.md). R11 cerrado ([`34`](34-esbozo-revision-r11.md)).  
**Gate B:** [`30-gate-catalogo-p2.md`](30-gate-catalogo-p2.md). **Gate C:** [`31-gate-plataforma-r9.md`](31-gate-plataforma-r9.md).  
**Acta inventario:** 2026-12-02 (actualizada gate 215).

**Prerrequisito:** R8 Ola 1 (ticket, backup, HID) cerrada en código; R7 catálogo barrio ✅.  
**Excluye:** emisión SII, cola DTE, Kora ([`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md)); fiado (DEC-068); piloto hardware **impresora térmica / cuña HID / BLE**; Transbank live; venta por peso (balanza).

Companion foto/HTML sigue siendo el escáner usable sin hardware adicional.

```mermaid
flowchart LR
  gate210[Gate_210]
  hygA[GateA_211_214]
  catB[GateB_215_220]
  platC[GateC_221_222]
  park[Parqueado_fiscal]
  gate210 --> hygA --> catB --> platC
  platC -.-> park
```

## Objetivo

Cerrar pendientes de **datos e inventario** (ocultar SKU, cifrado local), **catálogo avanzado barrio** (foto, dimensiones, lotes, FEFO) y **decisiones de plataforma** (Windows canónico, OpenAPI), sin bloquear por periféricos ni fiscal.

R8 Olas 2–3 de [`28-plan-revision-operacion-tienda.md`](28-plan-revision-operacion-tienda.md) se ejecutan aquí.

## Inventario 2026-12-02

| Ámbito | Pendiente | Notas |
|--------|-----------|--------|
| Gate A | 211–213 ✅ | 214 N/A (DEC-038) |
| Gate B | 215–220 ✅ | Ver doc 30 |
| Gate C | 221–222 ✅ | DEC-026 + OpenAPI |
| Ops | Push main | Sincronizado con remoto (post-222) |
| Tests | e2e HID | No bloquea (sin hardware) |
| Parqueado | Impresora/HID/BLE, Transbank live, SII/Kora, fiado, RF-013, pesables | DEC-030/031 abiertas |

## Gate A — Higiene de datos (211–214)

| # | Slice | Capa | Entregable | RF / RNF | DoD |
|---|-------|------|------------|----------|-----|
| 210 | SLICE-210 | Docs | Gate R9 | — | SC-210-DOC |
| 211 | SLICE-211 | Core | Soft delete producto (`hidden`) | RF-106 | SC-211-* |
| 212 | SLICE-212 | POS | UI ocultar SKU (supervisor/dueño) | RF-106 | SC-212-UI |
| 213 | SLICE-213 | Adapters | Cifrado DB reposo | RNF-012, RF-107 | SC-213-* |
| 214 | SLICE-214 | Core | Auditoría campos mínimos | RF-070 | **N/A** si gate cierra DEC-038 |

Orden: **211–212** antes de **213** (esquema producto antes de cifrar).

## Gate B — Catálogo P2 (215–220)

Matriz discovery: [`26-discovery-negocio-barrio.md`](26-discovery-negocio-barrio.md) P2-1…3. Sin import RF-013 (complemento).

| # | Slice | Capa | Entregable | RF | DoD |
|---|-------|------|------------|-----|-----|
| 215 | SLICE-215 | Docs | Gate catálogo + enmienda DEC-009 | RF-108/109 | SC-215-DOC ✅ |
| 216 | SLICE-216 | Core | Foto local por SKU | RF-108 | SC-216-* ✅ |
| 217 | SLICE-217 | POS | Foto en alta y Vender | RF-108 | SC-217-UI ✅ |
| 218 | SLICE-218 | Core | Peso/dimensiones (datos; sin venta por kg) | RF-109 | SC-218-* ✅ |
| 219 | SLICE-219 | Core | Stock por lote | RF-085 ext. | SC-219-* ✅ |
| 220 | SLICE-220 | Core | FEFO en checkout | RF-085 ext. | SC-220-* ✅ |

**DEC-009 (enmienda SLICE-215):** stock en unidades enteras; peso solo informativo en ficha; cobro no por kg.

## Gate C — Plataforma (221–222)

| # | Slice | Capa | Entregable | DEC | DoD |
|---|-------|------|------------|-----|-----|
| 221 | SLICE-221 | Docs | Windows POS canónico; companion móvil | DEC-026 | SC-221-DOC ✅ |
| 222 | SLICE-222 | Ops | OpenAPI desde contrato 07 | DEC-037 | SC-222-* ✅ |

DEC-030 (orden cobro vs DTE) y DEC-031 (Kora) quedan con programa fiscal (doc 20b).

## Parqueado (sin filas en doc 10)

| Tema |
|------|
| Piloto impresora / cuña HID / BLE |
| Transbank no-sandbox |
| SII, CAF, certificado live, Kora |
| Fiado, Mercado Pago, ERP, omnicanal |
| Import colaborativo RF-013 |
| Venta por peso / balanza |

## Cierre documental R8 (incluido en SLICE-210)

- Ola 1 R8: código ✅; runbook [`r8-ticket-backup-hid-pilot.md`](../runbooks/r8-ticket-backup-hid-pilot.md) **aplazado** hasta disponer de impresora/cuña.
- Rename UI **Cambio de producto** en commit del gate 210.

## Referencias

- DEC: [`DEC-035-018-r9.md`](decisiones/DEC-035-018-r9.md), [`DEC-038-auditoria-r9.md`](decisiones/DEC-038-auditoria-r9.md), [`DEC-026-037-r9.md`](decisiones/DEC-026-037-r9.md)
- Acceptance gate: `test/acceptance/slice_210_gate_r9.md`
- Plan entregas: [`10-plan-entregas.md`](10-plan-entregas.md) filas 210–222