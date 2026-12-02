# 28 — Revisión R8 · Operación de tienda (sin SII/DTE)

**Estado:** Ola 1 **cerrada en código** (203–209 ✅). Olas 2–3 continúan en [`29-plan-revision-higiene-catalogo.md`](29-plan-revision-higiene-catalogo.md) (R9).  
**Prerrequisito:** companion HTML SLICE-198–202 ✅; R7 catálogo barrio ✅.  
**Excluye:** emisión SII, cola DTE, Kora ([`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md)). **RF-034 fiado:** fuera del producto ([DEC-068](decisiones/DEC-068-fiado-fuera-r5.md)).

## Objetivo

Impresión de **comprobante de caja** (no boleta SII), **backup/restore** local de datos POS, y escáner **HID** (cuña teclado) junto al companion WiFi.

## Ola 1 (cerrada)

| # | Slice | Capa | Entregable | RF | DoD |
|---|-------|------|------------|-----|-----|
| 203 | SLICE-203 | Docs | Gate R8 + DEC-027/028/036 | — | SC-203-DOC ✅ |
| 204 | SLICE-204 | Core | `ReceiptPrinter`, `PrintSaleReceipt` | RF-103 | SC-204-* ✅ |
| 205 | SLICE-205 | POS | Imprimir al cobrar / reimprimir | RF-103 | SC-205-UI ✅ |
| 206 | SLICE-206 | Adapters | ESC/POS red/archivo | RF-103 | SC-206-* ✅ |
| 207 | SLICE-207 | Core/POS | Export backup dueño | RF-104 | SC-207-* ✅ |
| 208 | SLICE-208 | Core/POS | Restore con confirmación | RF-104 | SC-208-* ✅ |
| 209 | SLICE-209 | POS | HID en Vender / alta | RF-105 | SC-209-UI ✅ |

**Piloto manual** (impresora, cuña): [`runbooks/r8-ticket-backup-hid-pilot.md`](../runbooks/r8-ticket-backup-hid-pilot.md) — **aplazado** hasta disponer de hardware.

## Olas 2–3 (en R9)

| Tema | Remitido a |
|------|------------|
| Soft delete, cifrado DB, auditoría | R9 Gate A (210–214) en doc 29 |
| Foto, peso, FEFO | R9 Gate B (215–220) en doc 29 |

## Referencias

- DEC: [`DEC-027`](decisiones/DEC-027-028-036-r8.md), [`DEC-028`](decisiones/DEC-027-028-036-r8.md), [`DEC-036`](decisiones/DEC-027-028-036-r8.md)
- Acceptance: `test/acceptance/slice_203_gate_r8.md` … `slice_209_hid_scanner.md`