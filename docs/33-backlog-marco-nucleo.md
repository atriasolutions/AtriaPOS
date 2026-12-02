# 33 — Backlog núcleo dentro del marco Atria

**Estado:** inventario post-R10 (2026-12-02). **Programa activo:** R11 ([`34`](34-esbozo-revision-r11.md), DEC-075, filas 229–233 en [`10`](10-plan-entregas.md)).  
**Cola fuera de R11:** PLU, margen, cliente habitual, e2e `pos_app`, RF-052.  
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
| A-1 | Anulación restaura **lotes FEFO** | RF-032 + RF-085; [`slice_220_fefo_checkout.md`](../test/acceptance/slice_220_fefo_checkout.md) | Core | Corrección; DEC-075 en R11 |
| A-2 | e2e `pos_app` verdes (`ci-local`) | R10: ~8 tests rojos | POS tests | — (calidad, paralelo) |

### B — Extensiones mostrador / inventario (una tienda)

| ID | Tema | Límite (no salir) | RF | Esfuerzo |
|----|------|-------------------|-----|----------|
| B-1 | **Hold** (carro en espera) | Máx. N carros por **turno**; etiqueta libre; **no** cotización, preventa ni sync | RF-030 ext. (borrador RF-110 en R11) | Core + UI |
| B-2 | **Lista de reposición** | Pedir ≈ max(0, umbral − stock); **sin** OC ni proveedor | RF-022 / RF-087 ext. (RF-111) | Core + UI |
| B-3 | **PLU corto** interno | Campo opcional + búsqueda local; no catálogo global | RF-010/011 ext. | Core + UI |
| B-4 | Cliente habitual **factura** | Extender `InvoiceCustomer`; RUT/nombre; **sin** saldo ni historial loyalty | API factura existente | Core + UI |
| B-5 | **Margen por producto** | `costClp`; reporte supervisor; sin BI | RF-061 [S] | Core + UI |

### C — RF escritos, no mezclar con R11 fiscal

| ID | RF | Nota |
|----|-----|------|
| C-1 | RF-052 [S] boleta correo/WhatsApp | Valor real con DTE live → post-R3 |
| C-2 | RF-092 barcode en PDF etiquetas | Catálogo local; “próximamente” en UI |
| C-3 | RF-003 / cola SII live | **Programa `20b`**, no R11 |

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

## Prioridad (R11 autorizado)

1. A-1 void + lotes.  
2. B-1 hold.  
3. B-2 reposición.  
4. Cola 33: B-3…B-5, A-2 (o A-2 **antes** si se exige `ci-local` verde).  
5. C-1…C-3 en sus programas.

## Relación con WinPOS (caja + inventario)

Lo comparable **dentro del marco** es hold, reposición simple y kardex coherente al anular. Loyalty, ERP, rompefilas de cadena, cotizaciones y OC **no** se adoptan.

## Referencias

- Plan R10 cerrado: [`32-plan-revision-piloto-r10.md`](32-plan-revision-piloto-r10.md)  
- Plan R11: [`34-esbozo-revision-r11.md`](34-esbozo-revision-r11.md) · gate [`34-gate-r11.md`](34-gate-r11.md) · DEC-075  
