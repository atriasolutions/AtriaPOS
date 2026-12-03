# 33 — Backlog núcleo dentro del marco Atria

**Estado:** **R12 cerrado** (235–239 ✅, [`35`](35-esbozo-revision-r12.md), DEC-077…080). R11 ✅ (229–233).  
**Cola abierta:** **SLICE-243** cola DTE (programa R3). RF-052 (C-1, SLICE-247). **A-2 ✅** 240. **C-3 plan ✅** [`21-plan-revision-3.md`](21-plan-revision-3.md) / DEC-082 / gate [`37`](37-gate-r3.md). **Companion:** SLICE-234 ✅.  
**Fuera de este inventario:** fiscal live / Kora — [`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md).

Benchmark informal (WinPOS-like caja + inventario, **sin IA**): conversación producto 2026-12-02. No copiar marketing de terceros; solo capacidades típicas de mostrador.

## Marco (límites)

Fuentes: [`00-contexto-y-alcance.md`](00-contexto-y-alcance.md), [`04-requisitos-funcionales.md`](04-requisitos-funcionales.md), parqueado en [`29-plan-revision-higiene-catalogo.md`](29-plan-revision-higiene-catalogo.md), DEC-068, DEC-009-R9, DEC-026, DEC-074.

| Dentro | Fuera (no candidato núcleo) |
|--------|------------------------------|
| Una tienda, CLP, local-first | ERP, cadena, traspasos, omnicanal, delivery |
| Caja Windows + companion LAN | POS móvil como caja; BLE obligatorio |
| Stock en unidades enteras | Venta por kg / balanza; variantes talla-color |
| DTE en núcleo (fake en piloto) | SII producción, Transbank live (otro programa) |
| Kora opcional, no bloqueante | Integración obligatoria CRM/Kora |
| Inventario, turno, venta, NC, lotes | Fiado (DEC-068), loyalty, cupones masivos |
| | Cotizaciones, remisiones, OC a proveedores |
| | Import catálogo colaborativo RF-013 |
| | Funciones de inteligencia artificial |

## Ya cubierto (no reimplementar)

| Ámbito | Qué hay |
|--------|---------|
| Venta | Carro, checkout, pago combinado, promos línea/pack, código vendedor, anulación (stock global), NC, cambio producto, factura + receptor |
| Caja | Turno, cierre por medio, retiros/ingresos |
| Inventario | Stock, merma, guía/lote, FEFO en venta, conteo, cierre inventario, umbral + insights |
| Catálogo | Foto, dimensiones informativas, ocultar SKU, categorías/marca |
| Ops | Cifrado DB, backup ZIP, HID, ESC/POS, companion HTML, perfil tienda |
| Fiscal/pagos | Cola DTE, gateway fake; terminal stub/sandbox |

## Candidatos dentro del marco

Capas: **A** deuda de comportamiento; **B** extensión natural; **C** RF [S]/[C] ya en doc 04, aún no producto.

### A — Consistencia (deuda)

| ID | Tema | RF / evidencia | Esfuerzo | DEC |
|----|------|----------------|----------|-----|
| A-1 | Anulación restaura **lotes FEFO** | RF-032 + RF-085; SLICE-230 ✅ | Core | DEC-075 |
| A-2 | e2e `pos_app` verdes (`ci-local`) | SLICE-240 ✅ | POS tests | — (calidad, paralelo) |

### B — Extensiones mostrador / inventario (una tienda)

| ID | Tema | Límite (no salir) | RF | Esfuerzo |
|----|------|-------------------|-----|----------|
| B-1 | **Hold** (carro en espera) | Máx. 3/turno; etiqueta; **no** cotización; SLICE-231 ✅ | RF-030 ext. | Core + UI |
| B-2 | **Lista de reposición** | Pedir = umbral − stock; **sin** OC; SLICE-232 ✅ | RF-022 ext. | Core + UI |
| B-3 | **PLU corto** interno | SLICE-235 ✅ | RF-010/011 ext. | Core + UI |
| B-4 | Cliente habitual **factura** | SLICE-237 ✅ | RF-097 ext. | Core + UI |
| B-5 | **Margen por producto** | SLICE-236 ✅ | RF-061 [S] | Core + UI |

### C — RF escritos, no mezclar con R11 fiscal

| ID | RF | Nota |
|----|-----|------|
| C-1 | RF-052 [S] boleta correo/WhatsApp | **Defer** DEC-081 hasta DTE live + plan R3 |
| C-2 | RF-092 barcode en PDF etiquetas | SLICE-238 ✅ |
| C-3 | RF-003 / cola SII live | Plan R3 ✅; implementación slices 243–248 |

No mezclar en el mismo gate: pinpad live, ticket térmico piloto (227 N/A).

```mermaid
flowchart TB
  marco[Marco_00_04_DEC]
  a[A_void_FEFO_e2e]
  b[B_hold_reposicion_PLU_margen]
  c[C_RF_052_092]
  out[Fuera_fiado_ERP_SII]
  marco --> a
  marco --> b
  marco --> c
  marco -.-> out
```

## Prioridad (post-R12)

1. **SLICE-243** cola DTE ([`21-plan-revision-3.md`](21-plan-revision-3.md)).  
2. **C-1** RF-052 en SLICE-247.  
3. Mantener `ci-local` en verde (SLICE-240).

## Relación con WinPOS (caja + inventario)

Lo comparable **dentro del marco** es hold, reposición simple y kardex coherente al anular. Loyalty, ERP, rompefilas de cadena, cotizaciones y OC **no** se adoptan.

## Referencias

- Plan R10 cerrado: [`32-plan-revision-piloto-r10.md`](32-plan-revision-piloto-r10.md)  
- Plan R11: [`34-esbozo-revision-r11.md`](34-esbozo-revision-r11.md) · gate [`34-gate-r11.md`](34-gate-r11.md) · DEC-075  
- Plan R12: [`35-esbozo-revision-r12.md`](35-esbozo-revision-r12.md) · gate [`35-gate-r12.md`](35-gate-r12.md) · DEC-077…080  
- Plan R3: [`21-plan-revision-3.md`](21-plan-revision-3.md) · prep [`36-gate-r3-prep.md`](36-gate-r3-prep.md) · gate [`37-gate-r3.md`](37-gate-r3.md) · DEC-082  
