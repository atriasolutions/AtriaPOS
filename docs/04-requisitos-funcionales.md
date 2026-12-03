# 04 — Requisitos funcionales

Prioridad: **M** = Must (MVP), **S** = Should (1.5), **C** = Could (2).

## Identidad y configuración

### RF-001 [M] Alta de tienda

**Descripción:** Registrar tienda con RUT, razón social, giro y configuración de impuestos.

**Criterios de aceptación**

- Dado que no existe tienda, cuando el dueño completa datos válidos y confirma, entonces se persiste la tienda y queda sesión activa.
- Dado RUT inválido, cuando intenta guardar, entonces rechaza con mensaje claro.

### RF-002 [M] Usuarios y roles

Roles MVP: `DUENO`, `SUPERVISOR`, `CAJERO`.

| Acción | Dueño | Supervisor | Cajero |
|--------|:-----:|:----------:|:------:|
| Vender | ✓ | ✓ | ✓ |
| Ajustar inventario | ✓ | ✓ | — |
| Cerrar caja | ✓ | ✓ | — |
| Configurar precios/costo | ✓ | ✓ | — |
| Gestionar usuarios | ✓ | — | — |

### RF-081 [M] Permisos heredados Atria POS (SLICE-61)

- Dado rol cajero, cuando evalúa permisos, entonces solo `vender` y `consultarStock` (más herencia futura por plantilla).
- Dado jefe de turno (`supervisor`), cuando evalúa, entonces incluye permisos de cajero y operación de turno (reportes, auditoría, inventario, caja).
- Dado jefe de tienda (`dueno`), cuando evalúa, entonces incluye jefe de turno y `gestionarUsuarios`.
- Dado acción protegida, cuando el rol no tiene permiso en matriz, entonces `PERMISO_DENEGADO`.

### RF-080 [M] Perfil usuario (revisión 2, SLICE-60)

Campos: `id` (UUID), nombre, apellido, RUT persona, `username`, PIN.

- Dado dueño autenticado, cuando crea usuario con datos válidos, entonces persiste UUID y `username` único en la tienda.
- Dado login, cuando ingresa `username` y PIN correctos, entonces abre sesión con rol correspondiente.
- Dado `username` con ñ/Ñ al tipear, cuando confirma, entonces el sistema la sustituye por n/N (UI y dominio) sin mensaje «sin ñ» (SLICE-78, amend DEC-047).
- Dado PIN con letra ñ, cuando intenta crear o autenticar, entonces rechaza con `VALIDACION`.
- Dado RUT persona inválido, cuando crea usuario, entonces rechaza con `VALIDACION`.
- Dado nombre/apellido con tildes o ñ, cuando crea usuario, entonces acepta (solo credenciales sin ñ).

Listado y edición (SLICE-70):

- Dado dueño autenticado, cuando lista usuarios de la tienda, entonces ve perfiles con username, nombre, RUT y rol (sin PIN).
- Dado dueño, cuando edita nombre, apellido, RUT o rol de cajero/supervisor, entonces persiste y actualiza `displayName`.
- Dado dueño, cuando envía PIN nuevo opcional válido, entonces el usuario inicia sesión con ese PIN; si omite PIN, el anterior sigue vigente.
- Dado usuario con rol `DUENO`, cuando edita, entonces no puede cambiarse el rol; `username` permanece inmutable.
- Dado supervisor o cajero, cuando lista o edita usuarios, entonces `PERMISO_DENEGADO`.

### RF-003 [S] Certificado SII

Carga de certificado y validación de vigencia (sin almacenar clave en texto plano en logs).

---

## Catálogo

### RF-010 [M] Crear producto en tienda

Campos mínimos: nombre (equivale a descripción operativa en ticket), precio venta, opcional barcode salvo perfil con `barcodeRequired`, opcional costo.

- Dado supervisor autenticado, cuando crea producto con precio &gt; 0, entonces queda disponible en búsqueda y POS.
- Dado barcode duplicado en tienda, cuando intenta crear, entonces advierte o rechaza según política configurada (`PERMITIR_DUPLICADO_BARCODE`).
- Dado override efectivo `barcodeRequired` (DEC-073, RF-099), cuando intenta crear sin código de barras, entonces `VALIDACION`.
- Dado productos ya cargados sin barcode antes de activar el flag, entonces siguen vendibles (grandfather en creación; actualización en slice posterior si aplica).

### RF-011 [M] Buscar producto

Por texto, barcode manual o escaneo (cliente).

- Dado texto parcial del nombre, cuando busca en POS, entonces lista coincidencias ordenadas por relevancia en &lt; 500 ms (local).

### RF-010/011 ext. [S] PLU corto (SLICE-235, R12, DEC-077)

- Dado supervisor, cuando crea producto con **PLU interno** opcional (1–16 caracteres alfanuméricos y guion), entonces persiste normalizado en mayúsculas y es único en la tienda.
- Dado PLU duplicado o formato inválido, cuando guarda, entonces `CONFLICTO` o `VALIDACION` según caso.
- Dado PLU en producto, cuando busca por PLU exacto o parcial en Vender, entonces encuentra el producto (prioridad exacta sobre barcode).

### RF-012 [S] Stock inicial al crear producto

Opcional cantidad inicial.

### RF-013 [C] Importar desde base colaborativa

Fuera MVP; dejar interfaz `ProductCatalogPort` vacía.

### RF-100 [S] Catálogo orientado negocio de barrio (R7, borrador SLICE-190+)

Alcance planificado en [`27-plan-revision-catalogo-barrio.md`](27-plan-revision-catalogo-barrio.md). Discovery: doc 26.

- Dado dueño con preset **`negocio_barrio`** o `barcodeRequired` activo, cuando un supervisor crea producto, entonces el código de barras es obligatorio (DEC-073).
- Dado supervisor, cuando crea producto, entonces puede indicar **marca** opcional indexada en búsqueda (SLICE-194).
- Dado dueño o supervisor, cuando gestiona **categorías internas** de la tienda, entonces puede asignar categoría opcional al producto y filtrar en Vender (SLICE-195).
- Dado supervisor, cuando consulta ficha de producto con ingresos previos, entonces ve últimas recepciones con guía, lote y vencimiento si existen en movimientos (SLICE-196; solo lectura).
- Dado supervisor en alta producto, cuando define umbral de stock bajo, entonces persiste `lowStockThreshold` por SKU (SLICE-197; complementa RF-022).
- Fuera R7 v1: foto de producto, peso/dimensiones, FEFO, import colaborativo.

---

## Inventario

### RF-020 [M] Consultar stock

Por producto: cantidad disponible.

### RF-021 [M] Ajuste manual y merma

- Dado supervisor, cuando registra merma con motivo, entonces decrementa stock y audita movimiento.
- Dado cantidad resultante &lt; 0 y política estricta, entonces rechaza.

### RF-085 [M] Ingreso existencias con guía y lote (SLICE-65, UI SLICE-73)

Complementa inventario barrio: recepción trazable sin crear SKU en el acto. Pantalla **Ingreso existencias** en menú Operación (supervisor/dueño).

- Dado supervisor (o rol con `ajustarInventario`), cuando registra ingreso sobre **producto existente** con cantidad &gt; 0, **guía** y **lote** válidos, entonces incrementa stock y persiste movimiento `RECEPCION` con referencias.
- Dado producto inexistente, entonces `NO_ENCONTRADO`.
- Dado guía, lote o cantidad inválidos, entonces `VALIDACION`.
- Dado `POST .../adjustments` con motivo `RECEPCION`, entonces `VALIDACION` (usar ingreso dedicado API-004).
- El ingreso aparece en auditoría del día (RF-070) con guía y lote en el resumen.
- Dado sesión `receiptScan` en borrador con líneas escaneadas (RF-094), cuando confirma ingreso, entonces por cada producto persiste un movimiento `RECEPCION` con guía/lote de la sesión y marca sesión `confirmed` (SLICE-86).
- Dado supervisor en **Ingreso existencias** (SLICE-87), cuando elige modo por escaneo, inicia sesión y confirma, entonces la UI refleja el mismo flujo API; código desconocido puede abrir alta de producto con barcode precargado.

### RF-022 [S] Alerta stock bajo

Umbral por producto o global (`lowStockThreshold` por producto o default tienda).

- **RF-087 (SLICE-67):** consulta supervisor/dueño — listado bajo umbral y ranking; sin alerta persistente al cajero.
- **R6 Ola 2 (DEC-071, SLICE-181/182):** estado **visible al operador** en venta u operación (badge o lista); mismo umbral efectivo que RF-087; sin duplicar ranking ni push omnicanal.
- **SLICE-232 (DEC-075):** lista de reposición `suggestedQty = umbral − stock` (sin OC ni proveedor).

Materializado hoy solo en RF-087; alertas push fuera de MVP.

---

## Ventas (POS)

### RF-030 [M] Carro de venta

Agregar, cambiar cantidad, quitar ítem, ver total.

**SLICE-231 (DEC-075):** hasta **3** carros en espera por turno abierto, con etiqueta libre; no es cotización. Al cerrar el turno se descartan. UI Vender: **En espera** / **Retomar**.

### RF-082 [M] Carrito editable por roles de venta (SLICE-62)

Complementa RF-030 en revisión 2: operaciones de carro (API-002) requieren **sesión activa** y **`Permission.vender`**.

- Dado cajero, supervisor o dueño autenticado (plantilla Atria POS, RF-081), cuando crea carro, agrega, cambia cantidad o elimina línea, entonces la operación se permite.
- Dado sin sesión, cuando invoca endpoints de carro, entonces rechaza con credencial inválida (401).
- Dado cantidad de línea ≤ 0 al actualizar, entonces `VALIDACION`.

UI (SLICE-71): en pantalla **Vender**, cada línea del carro muestra cantidad con botones **− / +** y acción **quitar**; actualiza total vía API-002; roles con `vender` (cajero, supervisor, dueño).

### RF-083 [M] Planilla colaboradores (SLICE-63)

Colaboradores de mostrador con **código vendedor**, separados de usuarios POS (DEC-049).

- Dado jefe de tienda autenticado, cuando crea, lista, actualiza o desactiva colaborador con datos válidos, entonces persiste en planilla de la tienda.
- Dado código vendedor duplicado entre activos, cuando guarda, entonces `CONFLICTO`.
- Dado supervisor o cajero, cuando intenta administrar planilla, entonces `PERMISO_DENEGADO`.
- Dado código con ñ o fuera de formato (2–8, A–Z, 0–9), entonces `VALIDACION`.

### RF-084 [M] Código vendedor en venta (SLICE-64)

- **SLICE-144 / R5:** el requisito de código vendedor lo define el override `sellerCodeRequired` del perfil operativo (DEC-067); por defecto Atria sigue sin exigirlo (DEC-066 histórico).
- Dado checkout con `sellerCodeCheckout` activo, cuando confirma venta, entonces debe indicar `sellerCode` de colaborador **activo** en planilla.
- Dado `sellerCode` ausente, inválido o sin colaborador activo, entonces `VALIDACION` (400).
- Dado rol con `Permission.vender`, cuando lista colaboradores activos para venta, entonces solo códigos vigentes (API-011 `active`).
- La venta persiste `sellerCode` para trazabilidad; sin motor de comisiones en R2.

UI (SLICE-72): antes de confirmar cobro, el operador elige vendedor desde colaboradores activos o ingresa código; sin código válido no puede confirmar.

### RF-031 [M] Confirmar venta

- Descuenta stock (si aplica).
- Registra **uno o más** pagos (`EFECTIVO`, `DEBITO`, `CREDITO`, `OTRO`); suma de montos ≥ total; `changeClp` coherente (DEC-069, SLICE-170).
- **Pago combinado (R6):** válido en boleta y factura; solo tramos efectivo y vuelto afectan arqueo de caja.
- Dispara emisión DTE sobre total de venta (con promos post-Ola-2: total post-descuento).

### RF-032 [M] Anular venta del día

Solo rol supervisor/dueño, dentro de ventana configurable (ej. mismo turno). Restaura stock global y, si la venta consumió lotes FEFO (RF-085), los tramos de lote (SLICE-230).

### RF-033 [S] Promoción pack / descuento línea

Fuera de R5 (DEC-068); **R6 Ola 2** (DEC-071, SLICE-177/178, gate SLICE-176).

- Descuento **% por línea** (1–50 % sobre subtotal línea; redondeo CLP DEC-008).
- **Pack N×M** mismo SKU: N unidades pagadas, M gratis en carrito (mismas unidades, mismo producto).
- Promos aplican **antes** de `saleTotalClp`, pagos y emisión DTE (total post-descuento).
- **Fuera v1:** cupones con código, promos cross-SKU, fiado (RF-034), tope diario opcional (retrasa impl. si aplica).

### RF-034 [S] Fiado

Cliente con saldo; no bloquea MVP si se pospone a SLICE-7.

---

## Caja

### RF-040 [M] Apertura de turno

Saldo inicial en efectivo.

### RF-041 [M] Cierre de caja

Reporte: ventas por medio, efectivo esperado vs contado, diferencia.

- Dado turno con ventas en varios medios, cuando supervisor cierra caja, entonces el reporte incluye **totales agregados por medio de pago** (ventas no anuladas, SLICE-174).
- Dado movimientos de caja en el turno (RF-042), cuando calcula efectivo esperado, entonces incluye ingresos y retiros registrados (DEC-070).

### RF-042 [S] Retiros / ingresos de efectivo en turno

- Dado turno abierto y supervisor o dueño autenticado, cuando registra retiro o ingreso con monto positivo, entonces persiste movimiento ligado al turno y usuario.
- Dado cajero sin permiso, cuando intenta registrar movimiento, entonces `PROHIBIDO`.
- Dado retiro que dejaría efectivo esperado negativo, cuando confirma, entonces `VALIDACION`.
- Dado turno cerrado, cuando intenta registrar, entonces `VALIDACION`.

---

## Fiscal (DTE)

### RF-050 [M] Emitir boleta electrónica

Al confirmar venta conectada y certificado válido. Tipos **39** (boleta) y **61** (nota de crédito electrónica, SLICE-92).

### RF-051 [M] Cola offline / fallo SII

Venta queda `PENDIENTE_DTE`; reintento manual o automático al reconectar.

### RF-052 [S] Envío boleta por correo/WhatsApp

Canal configurable.

---

## Reportes

### RF-060 [M] Ventas del día

Total, ticket promedio, cantidad transacciones.

### RF-061 [S] Margen por producto (SLICE-236, R12, DEC-078)

- Costo opcional en alta/ficha (`costClp`, supervisor, `configurarCatalogo`).
- Listado **Margen por producto**: precio venta, costo, margen $ y % sobre venta; sin costo → sin dato en margen.
- Costo visible solo con `consultarReportes` (no en búsqueda Vender ni listado cajero).

### RF-062 [C] Export CSV para contador

Supervisor o dueño exporta ventas en rango de fechas locales (SLICE-179/180, gate SLICE-176).

- Dado rango **fromDate–toDate** inclusive, cuando la diferencia supera **31 días**, entonces rechaza con `VALIDACION` (mismo tope que RF-086).
- Dado rango válido, cuando exporta, entonces CSV **UTF-8** con columnas mínimas: `fecha_local`, `sale_id`, `total_clp`, `change_clp`, `document_type`, `dte_status`, `folio`, `status_venta`, `payment_summary` (texto p. ej. `EFECTIVO:6000;DEBITO:4000`, coherente con SLICE-174), `seller_code`.
- Dado flag `includeInvoiceRut` en request, entonces columna opcional `rut_receptor` solo para ventas factura (PII mínima).

Contrato borrador: **API-013** en doc 07; implementación SLICE-179.

---

## Trazabilidad

### RF-070 [M] Auditoría mínima

Quién confirmó venta, quién ajustó stock, timestamp (sin PII innecesaria).

Ampliado por **RF-086** (rango y categorías).

### RF-086 [M] Auditoría por rango y categoría (SLICE-66)

Supervisor o dueño consultan eventos entre fechas locales (máx. **31 días** inclusive), con filtro opcional por categoría: **VENTAS** (`CONFIRMA_VENTA`, `ANULA_VENTA`), **INVENTARIO** (ajustes excepto motivo venta), **USUARIOS** (altas usuario POS), **PAGOS** (stub vacío hasta integración Transbank). Compatibilidad: query `date=` de un día (RF-070). Pantalla **Auditoría** con rango y chips de categoría (SLICE-74); sin export.

### RF-087 [M] Stock insights (SLICE-67)

Supervisor o dueño consultan en un reporte: productos con **stock bajo** (stock ≤ umbral efectivo: `lowStockThreshold` por producto o default **5** unidades) y **ranking de más vendidos** en los últimos **30 días** calendario (unidades, ventas anuladas excluidas). Query `asOf` opcional; `limit` del ranking (default 10, máx. 50). Pantalla **Stock insights** en menú Operación (SLICE-73).

### RF-089 [M] Modelo plantilla Atria POS (SLICE-69)

Cada tienda tiene `posTemplateId`; en bootstrap solo **ATRIA_POS** es asignable. La plantilla define **features base**; el **rol** restringe operación (DEC-048). `GET .../pos-template` devuelve el **perfil efectivo** (plantilla ⊕ overrides, DEC-067). Menú según `PosMenuPolicy`: **SLICE-76**.

### RF-099 [M] Perfil operativo por tienda (R5, SLICE-162–165)

- Dado dueño autenticado, cuando consulta `GET .../store-operational-config`, entonces recibe `schemaVersion`, overrides guardados y lista `effectiveFeatures`.
- Dado dueño, cuando envía `PATCH` con flags v1 válidos, entonces persiste overrides y audita evento categoría CONFIG.
- Dado supervisor o cajero, cuando intenta `PATCH`, entonces `PROHIBIDO`.
- Overrides v1: `sellerCodeRequired`, `invoiceCheckoutEnabled`, `transbankEnabled`, `receiptRequiresGuiaLote`, `trackExpiryOnReceipt`, `inventoryCloseEnabled`, `dteEnabled` (ver DEC-067).
- Override v2 (R7, DEC-073, SLICE-191+): `barcodeRequired` — si efectivo `true`, alta de producto exige código de barras (RF-010).
- Preset fase 2 R7: `negocio_barrio` (SLICE-192); ver doc 24 y doc 27.
- Sin override: se mantiene el default de plantilla.
- RF-034 fiado queda **fuera** (DEC-068); RF-033 promos en **R6** Ola 2 (DEC-071).

### RF-088 [M] Cierre inventario (SLICE-68)

Con **turno abierto**, supervisor o dueño:

- Consultan **vista previa** con stock sistema y unidades vendidas en el turno por SKU.
- Envían **recuento manual** por producto; el sistema calcula `variance = contado - sistema`.
- Si `variance ≠ 0`, aplica movimiento **CORRECCION** y deja stock al contado; si es cero, solo registra la línea.
- Persiste cabecera y líneas de cierre para trazabilidad. Sin turno abierto → error alineado a SC-040. Pantalla **Cierre inventario** en menú Operación (SLICE-74).
- Dado sesión `countScan` en borrador con productos escaneados (RF-094), cuando confirma conteo (`confirm-count`), entonces aplica `CloseInventory` **solo** con esos SKU (conteo parcial v1) y marca la sesión `confirmed` (SLICE-88).
- Dado supervisor en **Cierre inventario** (SLICE-89), cuando elige modo por escaneo, inicia sesión y confirma, entonces la UI usa `ScannerIngress` y `confirm-count`; código desconocido puede abrir alta de producto.
- Dado listado de conteo (SLICE-152+), cada SKU exhibe **Sin contar** (sin cantidad), **Contado** (igual al stock sistema) o **Diferencias** (con delta signed); manual y por escaneo comparten la misma semántica visual.

---

### RF-091 [S] Listar catálogo con stock (SLICE-79)

- Dado sesión activa con permiso `consultarStock`, cuando solicita listado de productos de la tienda, entonces recibe ítems con nombre, precio, stock y payload QR.
- Dado rol sin permiso, cuando intenta listar, entonces `PERMISO_DENEGADO`.
- Dado sesión vencida, entonces `SESION_EXPIRADA`.
- Dado rol y plantilla con alta de catálogo (como menú «Nuevo producto», SLICE-84), cuando abre Stock de productos, entonces ve acción **Nuevo producto** que abre el mismo flujo de creación (RF-010).

### RF-092 [S] Exportar etiquetas QR (SLICE-81, SLICE-238)

- Dado productos seleccionados con QR y/o código de barras, cuando exporta a PDF, entonces genera hojas A4 con grilla de etiquetas (DEC-051) imprimibles.
- Sin QR ni barcode en el SKU seleccionado → se omite; si ninguno exportable, mensaje en UI (SLICE-238, DEC-080).
- EAN-13/8 o Code128 según largo del código almacenado; puede mostrar QR y barcode en la misma celda.

### RF-094 [M] Sesión de escaneo operativa (SLICE-85, DEC-052)

Borrador de ingreso o conteo por códigos antes de confirmar stock.

- Dado supervisor con `ajustarInventario`, cuando abre sesión `receiptScan` con guía y lote válidos, entonces obtiene sesión `draft`.
- Dado sesión `countScan`, cuando abre sesión, entonces no exige guía/lote.
- Dado sesión `draft`, cuando registra bip de barcode o QR de producto existente, entonces incrementa cantidad de la línea (+1 por bip; antirrebote 400 ms mismo código).
- Dado código sin producto, entonces `NO_ENCONTRADO`.
- Dado cajero sin permiso, entonces `PERMISO_DENEGADO`.
- Dado sesión confirmada o cancelada, cuando intenta nuevo bip, entonces `VALIDACION`.

### RF-095 [M] Cambio de producto en mostrador (SLICE-90–91, DEC-054)

- Dado supervisor con `cambiarProducto` y turno abierto, cuando registra cambio sobre línea de venta del turno, entonces ajusta stock y persiste `ProductExchange`.
- Dado diferencia de precio, entonces registra cobro o devolución con medios DEC-012 (sin Transbank).
- Dado boleta emitida, entonces exige flujo NC (RF-096) antes de cerrar cambio fiscal.
- Dado cambio parcial, cuando la suma de unidades cambiadas alcanza lo vendido, entonces rechaza excesos (`CONFLICTO`).
- Dado venta con DTE no emitida, cuando confirma cambio, entonces crea venta nueva por SKU entregado y movimientos `CAMBIO_DEVOLUCION` / `CAMBIO_ENTREGA` (SLICE-90).
- Dado supervisor con permiso, cuando abre **Cambio de producto** (`product_exchange`), consulta venta por `saleId`, elige línea y confirma cambio en UI (SLICE-91); cajero no ve el ítem de menú.

### RF-096 [M] Nota de crédito electrónica (SLICE-92, DEC-055)

- Dado venta con DTE emitida, cuando emite NC referenciada, entonces encola documento y revierte stock según reglas de anulación parcial/total.
- Dado venta solo `PENDIENTE_DTE`, entonces aplica anulación interna sin NC (`POST .../void`).
- Dado boleta emitida, `void` directo rechazado; usar `POST .../credit-notes` (total o parcial).
- Dado cambio con boleta emitida, cuando existe NC emitida que cubre la devolución, entonces permite `registerProductExchange` con `creditNoteId` (sin doble stock en devolución).

### RF-097 [M] Factura electrónica en venta (SLICE-93, DEC-055)

- Dado checkout con `documentType` factura y receptor válido (RUT, razón social, giro, correo, dirección, ciudad, comuna y teléfono), cuando confirma en plantilla con `invoiceCheckout`, entonces emite DTE tipo **33** (mismo pipeline que boleta) y recuerda al cliente por RUT.
- Dado boleta, no envía datos de receptor.
- Dado factura sin receptor o RUT inválido, entonces `VALIDACION`.
- Dado plantilla sin factura, entonces `VALIDACION` al elegir factura.

### RF-097 ext. [S] Clientes habituales factura (SLICE-237, R12, DEC-079)

- Dado cajero en cobro con factura, cuando hay receptores guardados en la tienda, entonces puede elegir uno desde lista (sin pantalla admin) y completar el formulario.
- Sin clientes guardados: solo ingreso manual / autocompletar por RUT al salir del campo.
- Sin saldo, loyalty ni historial de compras; solo datos de receptor persistidos.

### RF-098 [M] Companion web LAN (SLICE-95–105, DEC-056…058)

- Dado POS con servidor LAN activo, cuando supervisor muestra QR de flujo (vender/ingreso/conteo), entonces el código permite emparejar un dispositivo.
- Dado emparejamiento válido, cuando el companion envía scan por WebSocket, entonces el POS recibe el código en el canal del modo acordado.
- Dado segundo emparejamiento, entonces revoca el token del dispositivo anterior.
- Dado token expirado o inválido, entonces rechaza REST/WS.
- Dado modo VENDER, entonces alimenta `ScannerIngress` como BLE.
- Dado modo ingreso/conteo, entonces companion usa API `scan-sessions` con token companion.

### RF-075 [S] Apariencia claro/oscuro (SLICE-189)

- Dado cualquier rol con acceso a Opciones, cuando abre **Apariencia**, entonces puede elegir tema **Claro** u **Oscuro** en el dispositivo.
- Dado sin preferencia guardada, cuando arranca la app, entonces usa tema **Claro** por defecto.
- Dado que elige Oscuro y confirma, cuando reinicia la app en el mismo dispositivo, entonces conserva Oscuro.
- La preferencia no se sincroniza entre dispositivos ni usuarios (local al terminal).

### RF-103 [M] Comprobante de caja impreso (R8, SLICE-204–206)

- Dado venta confirmada y `receiptPrintEnabled`, entonces imprime comprobante interno (líneas, total, medios, `sale_id`).
- Dado fallo de impresora, entonces la venta permanece registrada y se informa al cajero.
- **No** imprime XML ni representación de DTE SII.

### RF-104 [M] Backup y restore local (R8, SLICE-207–208)

- Dado rol **DUENO**, cuando exporta backup, entonces genera archivo con manifest y hash del SQLite.
- Dado restore, entonces exige confirmación explícita antes de reemplazar datos.

### RF-105 [M] Escáner HID (R8, SLICE-209)

- Dado cuña USB en modo teclado, cuando escanea en Vender, entonces dispara la misma búsqueda/agregado que companion.
- Dado lectura duplicada en ventana corta, entonces ignora el segundo código.

### RF-106 [M] Ocultar producto del catálogo (R9, SLICE-211–212, DEC-035)

- Dado supervisor o dueño, cuando marca un SKU como oculto, entonces deja de aparecer en búsqueda de Vender.
- Dado ventas históricas del SKU, entonces se conservan líneas y movimientos (sin borrado físico).

### RF-107 [M] Cifrado de datos locales (R9, SLICE-213, DEC-018, RNF-012)

- Dado base SQLite en disco, entonces está cifrada en reposo.
- Dado restore de backup R8, entonces proceso documentado compatible con base cifrada.

### RF-108 [S] Foto de producto (R9, SLICE-216–217, gate 215)

- Dado archivo de imagen **local** por SKU (ruta en disco del dispositivo), entonces se muestra en ficha y opcionalmente en Vender.
- Sin almacenamiento en nube ni CDN en R9.
- Formatos MVP: JPEG/PNG; máximo **2 MB** ([`runbooks/r9-product-photos.md`](../runbooks/r9-product-photos.md)).

### RF-109 [S] Peso y dimensiones en ficha (R9, SLICE-218, DEC-009-R9)

- Dado producto vendido por **unidad entera**, cuando se registran gramos o medidas (largo/ancho/alto), entonces son **solo informativos** (stock y precio de venta no dependen del peso).
- Sin venta por kilogramo ni lectura de balanza en R9 (parqueado).

### RF-093 [S] Cambiar usuario / fin de sesión (SLICE-82)

- Dado sesión expirada, cuando opera en UI, entonces ofrece **Iniciar sesión** y vuelve a login.
- Dado sesión activa y **sin turno abierto**, cuando solicita cambiar sesión, entonces cierra sesión local y muestra login (carrito local se reinicia).
- Dado **turno abierto**, cuando solicita cambiar sesión, entonces rechaza con mensaje de cierre de caja primero (DEC-050).

---

## Clasificación núcleo vs complemento (Gate 2)

Completar en plan [`15`](15-plan-definicion-pre-implementacion.md) F0-3.

| ID | Ámbito | Núcleo |
|----|--------|:------:|
| RF-001…003 | Identidad / SII config | ✅ núcleo (cert); sync Kora = complemento |
| RF-010…013 | Catálogo | ✅ excepto RF-013 colaborativo = complemento |
| RF-020…022 | Inventario | ✅ |
| RF-030…034 | Ventas | ✅ excepto RF-034 **nunca** (DEC-068 R8); RF-033 en R6 |
| RF-103…105 | Operación tienda R8 | ✅ |
| RF-106…107 | Higiene R9 (ocultar, cifrado) | ✅ gate A |
| RF-108…109 | Catálogo P2 R9 | ✅ gate 215; impl. 216–218 |
| RF-040…042 | Caja | ✅ |
| RF-050…052 | Fiscal POS | ✅ núcleo propio; Kora DTE = complemento no obligatorio |
| RF-060…062 | Reportes | ✅ mínimo; export profundo = complemento |
| RF-070 | Auditoría | ✅ |