# 26 — Discovery «negocio de barrio»

**Estado:** borrador discovery (sin Gate ni slices)  
**Origen:** feedback de orientación producto — enfoque negocios de barrio; datos obligatorios/opcionales al crear producto; UI visual con apoyo externo.  
**Relación:** segmento D [`01-perfil-segmento-d.md`](01-perfil-segmento-d.md); multi-rubro [`24-plan-revision-multi-rubro.md`](24-plan-revision-multi-rubro.md); catálogo RF-010 en [`04-requisitos-funcionales.md`](04-requisitos-funcionales.md).

## 1. Contexto y criterio de éxito

### Segmento primario

Negocios de barrio en Chile: almacén, minimarket, botillería de paso, ferretería chica, librería de barrio. Características alineadas al doc 01: 1–3 locales, ~200–800 SKU típico, escaneo frecuente, cajero con poca formación digital, red variable.

### Arquetipos (para obligatoriedad variable)

| ID | Arquetipo | Ejemplo | Perecibles |
|----|-----------|---------|:----------:|
| A1 | Abarrote sin vencimiento | Lápices, limpieza seca | No |
| A2 | Abarrote con perecibles | Leches, snacks, conservas | Sí |
| A3 | Mezcla barrio típica | Almacén de esquina completo | Parcial |

### Fuera de alcance (este discovery)

Cadena multi-tienda, omnicanal/e-commerce, ERP/compras, catálogo colaborativo masivo (RF-013), fiado (RF-034), integraciones no listadas en doc 24.

### Criterio de éxito del discovery

- Matrices §3–§8 con columna **Hoy** rellenada.
- Backlog §9 ordenado P0/P1/P2 sin asignar slice.
- ≤5 preguntas bloqueantes §10 con dueño.
- Validación con colaborador de UI sobre §5 (wireframes) antes de amend RF o código.

---

## 2. Personas y momentos

| Persona | Momento / job | Pantalla o API hoy | Gap vs feedback |
|---------|---------------|-------------------|-----------------|
| Dueño | Configurar tienda y preset | `StoreConfigScreen`, RF-099 | Falta preset documentado «negocio barrio» |
| Dueño | Definir política de catálogo (barcode obligatorio) | Solo política duplicado barcode en dominio | No hay flag ni RF explícito |
| Supervisor | Alta producto en mostrador o desde ingreso escaneo | `ProductCreateScreen`, RF-010 | Faltan descripción, marca, foto; barcode opcional |
| Supervisor | Recepción con guía/lote (y caducidad si flag) | Ingreso existencias RF-085, SLICE-73/87 | Lote no vive en ficha SKU |
| Supervisor | Ajuste / merma | RF-021, UI operación | OK núcleo |
| Cajero | Buscar y vender (texto, barcode, companion) | Vender RF-011, companion R4 | OK núcleo |
| Cajero | Ver alertas stock bajo | SLICE-182 | OK |
| Supervisor | Export para contador | SLICE-180 RF-062 | OK barrio básico |
| Supervisor | Cierre inventario / conteo escaneo | RF-088, RF-094 | Preset activa flag; no todos los barrios |

---

## 3. Matriz de datos de producto (SKU maestro)

Leyenda **Barrio:** O = obligatorio recomendado segmento, R = recomendado, P = opcional.

### 3.1 Traducción feedback → filas

| Idea del feedback | Fila matriz | Nota |
|-------------------|-------------|------|
| «Código de barras» obligatorio | Barcode | Hoy opcional en RF-010; choca con productos sin etiqueta de fábrica |
| «Una descripción» | Nombre / descripción | Hoy solo `name`; ticket usa nombre |
| Lote, guía | Lote (recepción) | Ya en movimiento, no en SKU |
| Fecha de vencimiento | Caducidad | Flag `trackExpiryOnReceipt` en ingreso, no en SKU |
| Peso, alto, ancho, largo | Dimensiones / peso | No modelado |
| Foto | Imagen | No modelado |
| Marca | Marca | No modelado |
| «Lápices no vencen» | Política por arquetipo A1 | Sin UI «tipo producto» |

### 3.2 Tabla maestra

| Atributo | A1 | A2 | A3 | Barrio (ref.) | Hoy dominio/API/UI | ¿SKU / ingreso / ambos? | Riesgo si no se cubre |
|----------|:--:|:--:|:--:|---------------|-------------------|-------------------------|------------------------|
| Nombre (ticket) | O | O | O | O | Sí — `CreateProductRequest.name`, UI | SKU | Confusión en búsqueda |
| Descripción extendida | P | R | R | R | **No** — solo nombre | SKU | Detalle en ficha/export |
| Código de barras | R | O | O | O (feedback) | Opcional RF-010; UI `product_create_screen` | SKU | Doble digitación; sin escaneo |
| Precio venta CLP | O | O | O | O | Sí | SKU | — |
| Costo | P | R | R | R | Opcional API | SKU | Margen informal |
| Stock inicial | P | P | P | P | RF-012, UI | SKU (saldo) | — |
| `lowStockThreshold` | P | R | R | R | Sí producto (`RF-022`) | SKU | Sin alerta útil |
| Categoría / rubro interno | P | R | R | R | **No** en SKU | SKU | Orden visual catálogo |
| Unidad de venta (un/caja/kg) | P | R | R | R | **No** | SKU | Error cantidad en ferretería |
| Marca | P | P | R | P (feedback) | **No** | SKU | Búsqueda y reportes |
| Imagen / foto | P | P | P | P (feedback) | **No** | SKU (blob local futuro) | UX mostrador |
| Peso | P | P | P | P (feedback) | **No** | SKU | Venta por peso futuro |
| Alto / ancho / largo | P | P | P | P (feedback) | **No** | SKU | Bodega / etiquetas |
| Lote | — | R | R | P | **Ingreso** RF-085, no SKU | Ingreso | Trazabilidad parcial |
| Guía de despacho | — | R | R | P | **Ingreso** si `receiptRequiresGuiaLote` | Ingreso | Auditoría recepción |
| Fecha vencimiento | — | O | R | P | **Ingreso** si `trackExpiryOnReceipt` | Ingreso | No FEFO en venta |
| Bloquear venta sin stock | R | R | R | R | `blockWhenOutOfStock` | SKU | — |
| QR interno Atria | R | R | R | R | `qr_payload` RF-016 | SKU | Etiquetas internas |
| IVA / exento | R | R | R | R | Implícito MVP; factura RF-097 | SKU/tienda | Factura ocasional |
| Política barcode duplicado | R | R | R | R | `PERMITIR_DUPLICADO_BARCODE` | Config tienda | Caos en escaneo |

**Cobertura columna Hoy:** 19/19 filas (100 %).

---

## 4. Matriz de trazabilidad inventario

| Capacidad | Hoy | Hueco barrio | Nota |
|-----------|-----|--------------|------|
| Stock por SKU (un entero) | Sí RF-020 | — | Sin multi-almacén |
| Ingreso manual guía+lote | Sí RF-085 | UI solo si flags ON | Preset `retail_alimentos` |
| Ingreso por escaneo (sesión) | Sí RF-094 SLICE-86/87 | — | Alta producto con barcode precargado |
| Caducidad en línea de ingreso | Sí si `trackExpiryOnReceipt` | No en SKU ni en venta FEFO | A2/A3 |
| Conteo / cierre inventario | Sí RF-088 + flags | Barrio sin perecibles puede desactivar | A1 |
| Ajuste merma | Sí RF-021 | — | — |
| Alertas stock bajo | Sí RF-022 SLICE-181/182 | Umbral por producto poco expuesto en UI alta | Ver §9 P1 |
| Lotes múltiples mismo SKU | No | Recepciones sucesivas pierden lote en ficha | P2 inventario avanzado |
| FEFO al vender | No | Perecibles en A2 | P2 |
| Trazabilidad guía en auditoría | Sí RF-070 resumen ingreso | — | — |

**Cobertura Hoy:** 10/10 (100 %).

---

## 5. Matriz de pantallas y flujos

| Flujo | Pantalla / entrada hoy | Campos visibles hoy | Gap vs feedback | Diseño visual (tercero) |
|-------|------------------------|---------------------|-----------------|-------------------------|
| Crear producto | `ProductCreateScreen` | Nombre, precio, stock, barcode | Descripción, marca, foto, dimensiones; barcode debería ser O en barrio | **Alta** — orden campos, ayuda, escaneo en alta |
| Buscar en Vender | `SaleScreen` | Texto; chip stock bajo | Sin foto/marca en resultado | **Media** — tarjeta producto |
| Cobro | `CheckoutPanel` | Medios, combinado, terminal | OK R6 | Baja |
| Ingreso existencias | Stock receipt screens | Guía, lote, caducidad condicional | No enlaza datos a ficha SKU | **Media** |
| Stock lista + nuevo | `ProductStockListScreen` | Lista; enlace creación RF-084 | Mensaje barcode etiquetas «próximamente» | **Media** |
| QR etiqueta producto | Post-alta en creación | QR generado | Sin PDF masivo categorías barrio | Baja |
| Config tienda / preset | `StoreConfigScreen` | Overrides + presets SLICE-188 | Sin preset «barrio» | **Media** — diff preset |
| Export ventas CSV | `SalesExportScreen` | Rango fechas | Sin columnas marca/categoría (no existen) | Baja |
| Opciones / menú | `OptionsScreen` | Por plantilla RBAC | — | Baja (tema oscuro SLICE-189) |

**Cobertura Hoy:** 9/9 (100 %).

---

## 6. Matriz configuración tienda

Overrides vigentes v1 ([`StoreOperationalOverrides`](packages/core/lib/domain/store_operational_overrides.dart)):

| Override | Preset `retail_alimentos` | Propuesta **negocio barrio A3** (documental) | Preset `servicios` | Barrio A1 mínimo |
|----------|:-------------------------:|:--------------------------------------------:|:------------------:|:----------------:|
| `receiptRequiresGuiaLote` | ON | ON (recepción formal) | — | OFF |
| `trackExpiryOnReceipt` | ON | ON | — | OFF |
| `inventoryCloseEnabled` | ON | R (dueño elige) | OFF | OFF |
| `dteEnabled` | ON | ON | — | ON |
| `invoiceCheckoutEnabled` | — | R ocasional | ON | P |
| `transbankEnabled` | — | R | — | P |
| `sellerCodeRequired` | — | OFF | — | OFF |

**Preset nuevo propuesto (solo doc):** `negocio_barrio` — descripción «Almacén de barrio: guía/lote recomendados, caducidad solo si perecibles, DTE ON, cierre inventario opcional». Diff vs `retail_alimentos`: caducidad y cierre inventario **configurables por dueño** (A1 vs A2), no siempre forzados.

**Hoy en código:** presets `retail_alimentos`, `farmacia`, `servicios`, `mayorista`, `negocio_barrio` (SLICE-192).

**Cobertura Hoy:** 7/7 filas overrides (100 %).

---

## 7. Matriz no funcionales (barrio)

| RNF | Requerimiento barrio | Hoy | Gap |
|-----|----------------------|-----|-----|
| RNF-001 | Búsqueda &lt;500 ms hasta ~5k SKU | Sí; doc 01 asume 200–800 | OK |
| RNF-003 | Android 10+ / Windows | Sí | OK |
| RNF-010 | Offline ventas ≥8 h | Sí | OK |
| RNF-040 UX | Legible en sol (patio) | Tema claro default SLICE-189 | OK |
| RNF-041 | Escáner companion LAN | R4 / Bloque B | OK |
| RNF-043 | Controles ≥56 px; no solo color | Inventario chips SLICE-156 | Revisar formulario crear producto |
| RNF-031 | RF [M] con test automatizado | Catálogo cubierto | Nuevos RF catálogo pendientes discovery |

**Cobertura Hoy:** 7/7 (100 %).

---

## 8. Matriz fiscal Chile (MVP barrio)

| Necesidad barrio | Prioridad | Hoy | Notas |
|------------------|:---------:|-----|-------|
| Boleta electrónica | Must | RF-050, cola offline | Núcleo |
| Factura ocasional B2C | Should | RF-097 + flag | Mayorista ocasional en barrio |
| NC / cambio con DTE | Should | RF-096, cambio RF-095 | Supervisor |
| Datos tributarios en catálogo | Could | No | Fuera discovery |
| Certificado / ambiente SII | Must | RF-003, UI certificado | Dueño/supervisor |

**Cobertura Hoy:** 5/5 (100 %).

---

## 9. Backlog priorizado (sin slice ID)

Cada ítem referencia filas de matriz (§3–§8).

### P0 — Bloquea encaje «barrio» en catálogo y configuración

| # | Ítem | RF / propuesta | Matriz | Decisión §10 |
|---|------|----------------|--------|:------------:|
| P0-1 | Política barcode obligatorio vs generado interno | Amend RF-010 o flag tienda | §3 barcode | Q1 |
| P0-2 | Modelo nombre vs descripción (uno o dos campos) | RF-010 amend | §3 descripción | Q2 |
| P0-3 | Documentar preset `negocio_barrio` (overrides) y validar con 3 arquetipos | RF-099 doc 24 | §6 | Q4 |
| P0-4 | Matriz obligatoriedad por arquetipo → reglas de validación UI | Nuevo RF propuesto | §3.2 | Q1, Q2 |
| P0-5 | Wireframe alto producto (orden campos, escaneo, mensajes) | — | §5 | Workshop UI |

### P1 — Valor barrio sin romper núcleo

| # | Ítem | RF / propuesta | Matriz |
|---|------|----------------|--------|
| P1-1 | Marca en SKU + búsqueda | RF-010 extend | §3 marca |
| P1-2 | Categoría interna tienda (filtro Vender) | RF propuesto | §3 categoría |
| P1-3 | Exponer `lowStockThreshold` en alta producto | RF-022 UI | §3 umbral |
| P1-4 | Enlazar ingreso (lote/caducidad) con vista ficha producto (solo lectura) | RF-085 UI | §4 |
| P1-5 | Copy y ayuda contextual barrio en `ProductCreateScreen` | UX | §5 |

### P2 — Post barrio v1

| # | Ítem | RF / propuesta | Matriz |
|---|------|----------------|--------|
| P2-1 | Foto local por producto | RF propuesto | §3 imagen |
| P2-2 | Peso / dimensiones / venta por peso | Companion + SKU | §3 peso |
| P2-3 | Lote por línea de stock / FEFO | Inventario avanzado | §4 |
| P2-4 | Import categorías barrio (V2 catálogo) | RF-013 / doc 01 V2 | §1 |

---

## 10. Preguntas abiertas y validación

### Decisiones pendientes (sin DEC)

| ID | Tema | Opciones | Dueño sugerido | Bloquea |
|----|------|----------|----------------|:-------:|
| Q1 | Barcode en barrio | ✅ **(b)** Override `barcodeRequired` — [DEC-073](decisiones/DEC-073-barcode-required-override.md) | Producto | P0-1 |
| Q2 | Descripción vs nombre | ✅ **(a)** Un campo nombre | Producto | P0-2 |
| Q3 | Lote/vencimiento | (a) Solo ingreso hoy (b) Ficha SKU opcional (c) Stock por lote | Arquitectura | P2-3 |
| Q4 | Preset barrio | ✅ **(a)** Nuevo `negocio_barrio` — SLICE-192, doc 27 | Producto | P0-3 |
| Q5 | Foto producto v1 | (a) Sin imagen (b) Archivo local por SKU (c) Postergar hasta wireframe | Producto + UI | P2-1 |

### Checklist workshop colaborador UI

- [ ] Captura flujo actual `ProductCreateScreen` (claro y oscuro).
- [ ] Wireframe alta rápida con escáner (barcode primero).
- [ ] Wireframe alta completa A2 (caducidad solo si perecedero — copy).
- [ ] Orden campos: obligatorios arriba; opcionales en acordeón.
- [ ] Iconografía barrio (sin confundir con «marca comercial» Atria).
- [ ] Validar lectura en tablet 10" sol directo (RNF-040).
- [ ] Anexar enlaces Figma/drive en esta sección (no binarios en repo).

---

## Historial

| Fecha | Cambio |
|-------|--------|
| 2026-11-30 | Versión inicial discovery; matrices y backlog rellenados desde código y docs 04/24/01. |
| 2026-11-30 | Q1/Q2/Q4 cerrados; gate SLICE-190 y plan R7 doc 27. |

## Siguiente paso

Gate R7 cerrado en documentación (SLICE-190). Implementación: [`27-plan-revision-catalogo-barrio.md`](27-plan-revision-catalogo-barrio.md) slices 191–197.