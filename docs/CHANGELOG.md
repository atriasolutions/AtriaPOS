# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/).

## [Unreleased]

### Added

- SLICE-269: Higiene companion_web legacy (material_ui, imports); SC-269-*.
- SLICE-268: Higiene post-R15 (DEC-091), `coverage-core.ps1` umbral 80 % (`ci-local`/GHA); SC-268-*.
- SLICE-267: Cierre gate R15 SII producción; SC-267-DOC.
- SLICE-266: Evidencia piloto prod R15 CERRADO documental; SC-266-PILOT.
- SLICE-265: Guía `r15-jornada-supervisor-prod`; SC-265-DOC.
- SLICE-264: Plantilla `r15-piloto-campo-evidencia` (PREPARADO); SC-264-OPS.
- SLICE-263: Índice `r15-sii-produccion-indice` + enlaces R13/sii-piloto/gateway; SC-263-OPS.
- SLICE-262: Apertura gate R15 — DEC-090, `40-gate-r15-sii-produccion`, plan 40; SC-262-DOC.
- SLICE-261: Gate prep R15 SII producción — DEC-089, plan/gate 40, filas 261–267 doc 10; SC-261-DOC.
- SLICE-260: Cierre gate R14 complementos; SC-260-DOC.
- SLICE-259: Runbooks activación complementos R14 en tienda; SC-259-OPS.
- SLICE-258: SaleEmitted complement HTTP + factory; PosComposition Sale/Dte service; SC-258-*.
- SLICE-257: BoletaDelivery factory file/http, cableado PosComposition, runbook R14; SC-257-*.
- SLICE-256: Apertura gate R14 — DEC-088, plan 39 y gate 39 abierto; SC-256-DOC.
- SLICE-255: Gate prep R14 complementos — DEC-087, plan/gate 39, filas 255–260 doc 10; SC-255-DOC.
- SLICE-254: Cierre gate R13 piloto SII cert; SC-254-DOC.
- SLICE-253: Evidencia piloto campo R13 CERRADO documental; SC-253-PILOT.
- SLICE-252: Guía jornada supervisor cert R13; SC-252-DOC.
- SLICE-251: Plantilla evidencia `r13-piloto-campo-evidencia`; SC-251-OPS.
- SLICE-250: Índice unificado `r13-piloto-sii-cert-indice`; SC-250-OPS.
- SLICE-249: Gate R13 piloto SII cert — DEC-086, `38-plan`/`38-gate`, filas 249–254 doc 10; SC-249-DOC.
- SLICE-248: Cierre gate R3 — `37-gate-r3.md`, plan 21 y doc 33 actualizados; SC-248-DOC.
- SLICE-247: RF-052 `SendSaleBoleta` + UI post-cobro, `BoletaDeliveryPort` stub, DEC-085; SC-247-*.
- SLICE-246: `SaleEmittedComplementPort`, stub NoOp/recording, DEC-084; SC-246-*.
- SLICE-245: Runbook activación cert SII en tienda post-R10; SC-245-OPS.
- SLICE-244: Gateway replay en adapters CI + runbook `r3-dte-gateway-modos.md`; SC-244-*.
- SLICE-243: Cola DTE RF-051 — auth API-005, auto-retry DEC-083, UI tipo documento; SC-243-*.
- SLICE-242: Plan R3 fiscal — `21-plan-revision-3.md`, DEC-082, `37-gate-r3.md`, cierre prep 36; filas 242–248 doc 10; SC-242-DOC.
- SLICE-241: Gate prep R3 — DEC-081, `36-gate-r3-prep.md`, 20b ampliado; RF-052 defer; SC-241-DOC.
- SLICE-240: e2e `pos_app` verdes (A-2), OpenAPI cost/margins, helper cajero Opciones; SC-240-*.
- SLICE-239: Cierre gate R12 — `35-gate-r12.md`, filas 235–239 doc 10; SC-239-DOC.
- SLICE-238: Barcode en PDF etiquetas catálogo, DEC-080; SC-238-*.
- SLICE-237: Clientes habituales en factura — lista en cobro, DEC-079; SC-237-*.
- SLICE-236: Margen por producto — costo UI, `ListProductMargins`, DEC-078; SC-236-*.
- SLICE-235: PLU corto por tienda, búsqueda Vender, DEC-077; SC-235-*; gate R12 abierto (doc 35).
- SLICE-234: Companion HTML preview + envío confirmado (foto armed, DEC-061); SC-234-*.
- SLICE-233: Cierre gate R11 — 229–233 ✅, DEC-075; SC-233-DOC.
- SLICE-232: Lista de reposición (`suggestedQty` = umbral − stock, sin OC); OpenAPI restock-suggestions; SC-232-*.
- SLICE-231: Hold de carrito (máx. 3/turno, etiqueta, descarte al cierre); OpenAPI hold/resume/held-carts; SC-231-*.
- SLICE-230: Anulación restaura tramos FEFO (`VoidSale` + lotes); SC-230-*.
- SLICE-229: Gate R11 paridad caja/inventario — DEC-075, plan/gate doc 34, filas 229–233 doc 10; SC-229-DOC. Sin código hold/void-lote/reposición.
- Docs 33–34: backlog núcleo dentro del marco Atria; esbozo R11 (promovido a plan autorizado en SLICE-229).
- SLICE-228: Cierre gate R10 — evidencia agregada CERRADO, SC-028-03; SC-228-DOC.
- SLICE-227: Periféricos R8 N/A en piloto R10; SC-227-*.
- SLICE-226: Evidencia piloto R10 — `r10-piloto-evidencia.md` CERRADO DEC-074; SC-226-PILOT.
- SLICE-225: Guía jornada R10 — `r10-jornada-piloto.md`, índice tienda actualizado; SC-225-DOC.
- SLICE-224: Kit Windows R10 — runbook ampliado, `prepare-pos-windows-release.ps1`; SC-224-OPS.
- SLICE-223: Gate R10 piloto tienda — plan/gate doc 32, DEC-074, filas 223–228 doc 10; SC-223-DOC.
- SLICE-222: OpenAPI v0 desde doc 07 — `docs/openapi/atria-pos-v0.yaml`, build/check scripts, CI; DEC-037; SC-222-*.
- SLICE-221: Gate plataforma DEC-026 — doc 31, DEC-026-plataforma-r9, RNF-003, runbook Windows; SC-221-DOC.
- SLICE-220: FEFO en checkout — `applySaleConsumptionFefo`, movimientos por lote, validación stock lote; SC-220-*.
- SLICE-219: Stock por lote — `ProductLotStockRepository`, ingreso actualiza saldo, `listProductLotStock`, Drift v34; SC-219-*.
- SLICE-218: Peso/dimensiones informativos — `SetProductPhysicalSpecs`, Drift v33, API RF-109; SC-218-*.
- SLICE-217: UI foto SKU — ficha/alta/Vender, `ProductPhotoView`, selector archivo; `ProductSearchItem.photoLocalPath`; SC-217-UI.
- SLICE-216: Foto producto local — `ProductPhotoStorage`, `SetProductPhoto`, Drift v32, API photo, runbook; SC-216-*.
- SLICE-215: Gate catálogo P2 — doc 30, DEC-009-enmienda-r9, RF-108/109 listos, Q5 discovery, acceptance SC-215-DOC.
- SLICE-213: Cifrado reposo sqlite3mc, clave `.atria_db_key`, migración legado, manifest backup v2, runbook R9; SC-213-*.
- SLICE-212: UI ficha producto — ocultar en Vender (supervisor/dueño), lista stock con etiqueta, ingreso/ajuste incluye ocultos; SC-212-UI.
- SLICE-211: `catalogHidden` en producto, `SetProductCatalogHidden`, búsqueda Vender excluye ocultos, migración Drift v31, API `setProductCatalogHidden`, acceptance SC-211-*.
- SLICE-210: Gate R9 — doc 29, filas 210–222 doc 10, DEC-035/018/038/026/037, RF-106–109 borrador, acceptance SC-210-DOC.
- Acta inventario pendientes 2026-12-02 en doc 29 (próximo 211; 214 N/A; sin push).

### Changed

- Doc 28: Ola 1 R8 cerrada; olas 2–3 remitidas a R9; piloto periféricos aplazado.
- Menú y pantalla RF-095: **Cambio mostrador** → **Cambio de producto**.
- UX: etiquetas de usuario en español Chile (códigos de venta, respaldo, atajos de configuración, medios de pago y estados DTE en pantalla).

### Added

- SLICE-203–209 (R8 Ola 1): Gate doc 28; `PrintSaleReceipt` + `ReceiptPrinter`; UI ticket/reimprimir; ESC/POS; backup/restore ZIP dueño; HID cuña + `ScanDedupGate`; acceptance SC-203…209.
- SLICE-202: Piloto companion HTML en celular (Vender/ingreso/conteo) CERRADO sin incidencias; acta `slice_202_companion_html_pilot.md`.
- SLICE-201: Empaquetado `companion_html`, `prepare-companion-html.ps1`, CI y runbook sin build Flutter obligatorio; SC-201-* ✅.
- SLICE-200: Cliente web estático `apps/companion_html` — pair auto, foto nativa, decode, WS scan; SC-200-* ✅.
- SLICE-199: Companion LAN HTTP por defecto, sirve `companion_html`, QR sin CA; SC-199-* ✅.
- SLICE-198: Gate companion HTML — DEC-059/061 enmienda, contratos, acceptance; SC-198-DOC-* ✅.
- SLICE-197: `lowStockThreshold` en `CreateProduct` / alta POS; SC-197-*.
- SLICE-196: `ListProductReceiptHistory`, ficha producto con últimas recepciones (guía, lote, vencimiento); SC-196-*.
- SLICE-195: Categorías internas por tienda (`store_product_categories`, `products.category_id` Drift v30), filtro Vender y UI gestión; SC-195-*.
- SLICE-194: Campo `brand` en producto (Drift v29), búsqueda por marca, UI alta y subtítulo en Vender; SC-194-*.
- SLICE-193: `ProductCreateScreen` perfil barrio — banner, orden barcode primero, validación y escáner; SC-193-UI-*.
- SLICE-192: Preset `negocio_barrio` en `StoreOperationalPresetRegistry` (barcode, guía/lote, caducidad, DTE; cierre inventario OFF); SC-192-*.
- SLICE-191: Override `barcodeRequired`, feature `barcodeRequiredCatalog`, validación `CreateProduct`; UI toggle config tienda; SC-191-*.
- SLICE-190: Gate R7 catálogo barrio — doc 27, DEC-073, RF-100 borrador, amend RF-010/099, acceptance SC-190-DOC-*.
- SLICE-189: Tema oscuro Atria (`AtriaTheme.dark`), preferencia claro/oscuro por dispositivo (`shared_preferences`), selector en Opciones; SC-189-UI-*.
- SLICE-169: Revisión R6 — plan maestro doc 25, olas 1–3, Gate R6, DEC-069…072, API-012 borrador, slices 168–188 en doc 10 (registrado en commit bundle SLICE-176).
- SLICE-176: Gate Ola 2 — DEC-071; RF-033/062/022 en doc 04; borrador API-013; acceptance SC-176-01…06; pack documental R6 pendiente en un mismo commit.
- SLICE-177: Motor promos — `ApplyPromotions`, `CartLine.discountClp`/`promoId`, checkout post-descuento; Drift v28 `sale_lines`; SC-177-01…05.
- SLICE-178: UI Vender — diálogo promo % y 2×1; `SaleService.applyPromotion`; SC-178-UI/API.
- SLICE-179: `ExportSalesCsv` y `ReportService.exportSales` — CSV UTF-8, 31 días, payment_summary; SC-179-*.
- SLICE-180: Pantalla «Exportar ventas (CSV)» — menú supervisor/dueño, guardado en `exports`; SC-180-UI-*.
- SLICE-181: `ListLowStockAlerts`, API-014 `listLowStockAlerts`, alertas en `CheckoutResponse`; SC-181-*.
- SLICE-182: Badge y lista stock bajo en Vender; chip en búsqueda; aviso post-checkout; SC-182-UI-*.
- SLICE-183: Gate Ola 3 — DEC-072/API-015, runbook Transbank, cierre Ola 2 en maestro R6; SC-183-DOC-*.
- SLICE-184: `PaymentTerminalGateway`, fake, `ChargePaymentTerminal`, `PaymentTerminalService`; fallos `PAGO_RECHAZADO`/`TIMEOUT`; SC-184-*.
- SLICE-185: Adapter `TransbankSandboxPaymentTerminalGateway`, transporte HTTP/fake y factory `TRANSBANK_GATEWAY`; SC-185-*.
- SLICE-186: UI cobro terminal en Vender, `PaymentTerminalService` en composición; voucher en diálogo; SC-186-UI-*.
- SLICE-187: Presets rubro `StoreOperationalPresetRegistry`, `ApplyStoreOperationalPreset`, API list/apply; SC-187-*.
- SLICE-188: UI presets dueño con diff, auditoría CONFIG en trayectoria; cierre Ola 3 R6 en código; SC-188-*.
- SLICE-171: Modo **Combinado** en checkout (efectivo + una tarjeta o vuelto); e2e SC-171-UI-01…06; `CheckoutResponse` con `payments` y `changeClp` para diálogo post-venta.
- SLICE-172: Movimientos de caja en turno (API-012, Drift v27); ingreso/retiro con validación de efectivo esperado; `CloseShift` considera movimientos (sin totales por medio — 174).
- SLICE-173: Pantalla y menú Opciones para ingresos/retiros de caja; e2e SC-173-UI-01…04.
- SLICE-174: Cierre de turno con `paymentTotalsClp` en reporte y API (SC-174-01…03).
- SLICE-175: UI cierre con desglose de medios (`close_shift_payment_totals`); SC-175-UI-01/02. Ola 1 R6 (slices 170–175) cerrada en código.
- UI post-R5: franja reloj/fecha, barra Vender unificada (Opciones + reloj), configuración tienda por secciones, íconos de cobro con color, cambiar sesión en Opciones.
- SLICE-168: Pantalla Opciones agrupada por categoría (ventas, fiscal, inventario, administración).
- R5 / SLICE-161–167: Perfil operativo por tienda (GET/PATCH), UI dueño, menú/checkout/ingreso por flags; Transbank tarjetas si flag; caducidad en ingreso.
- SLICE-160: Companion LAN muestra nombre del producto tras escaneo aceptado.
- SLICE-159: Ajuste e insights con tarjetas, chips de alerta y CTA táctil.
- SLICE-158: Ingreso existencias alineado al kit táctil de inventario.
- SLICE-157: Cierre inventario con resumen, segmento y barra inferior táctil.
- SLICE-156: Kit táctil y chips accesibles para operación de inventario (RNF-043).
- SLICE-154–155: Cierre inventario con chips Contado/Sin contar/Diferencias y delta en rojo (manual y escaneo).
- SLICE-153: Cierre manual exige recuento de todos los productos del catálogo.
- SLICE-152: Estados Sin contar, Contado y Diferencias en el dominio de inventario.
- SLICE-149–151: Factura pide los 8 datos del receptor, los guarda por RUT y los precarga si el cliente vuelve.
- SLICE-146–148: Checkout elige efectivo, débito o crédito; efectivo pide monto y vuelto; botón **Cobrar** (56 px).
- SLICE-145: Medios `DEBITO` y `CREDITO` como registro; el cierre de caja sigue contando solo efectivo.
- SLICE-144: Checkout Atria sin código vendedor (DEC-066); la planilla permanece.
- SLICE-139–143: Companion Android UX v2 — shell LAN, CTA inferior, En la caja, piloto runbook.
- SLICE-138: App companion — ingreso manual de código en el visor (Escribir código).
- SLICE-137: PWA companion — cámara armed; botón Escanear antes de enviar al POS.
- SLICE-136: App companion — enlace bajo Más opciones; DEC-065 armed scan; runbooks piloto Android.
- SLICE-134: App companion — íconos Material en leer código, pegar enlace, Escanear y Salir de la caja.
- SLICE-133: App companion — textos “caja”, campo de enlace tras Pegar enlace, Salir de la caja.
- SLICE-135: App companion — visor con cámara amplia, chip Listo y botón Escanear ancho (deshabilitado sin código).
- SLICE-132: App companion — al conectar abre el visor de productos; Cerrar conexión vuelve al empareje.
- SLICE-131: App companion — la cámara no envía sola; botón **Escanear** manda un código al POS.
- SLICE-126…130: IP fresca al abrir QR, etiqueta Red en diálogo, score Ethernet/WiFi, aviso certificado sin hot-reload TLS, un pairing por apertura + botón Actualizar código.
- SLICE-125: Lectura del QR del POS ignora detections duplicadas; evita pantalla negra por doble `Navigator.pop`.
- SLICE-124: Reglas ProGuard en APK release para mobile_scanner/ML Kit; corrige NPE/genericError en cámara (piloto SC-124-01 en dispositivo).
- SLICE-123: Permiso de cámara antes del visor y error del escáner en español, con reintento.
- SLICE-122: La app Android lee el QR del POS con la cámara para conectar, sin pegar el enlace.
- SLICE-117…121: App Android `scanner_companion` — enlace `/c/`, pair, WebSocket, pantalla Conectar, cámara con dedup, integración y runbook APK.
- SLICE-116: DEC-063 companion Android LAN, cámara nativa, sin CA en el teléfono, mismo WebSocket.
- SLICE-115: Smoke companion `verify-companion-lan.ps1`, runbook piloto HTTPS alineado, acta cierre piloto 106–115.
- SLICE-114: TLS companion con IPv4 del QR al arranque, URL instalar CA en diálogo QR, aviso si IP ≠ certificado guardado.
- SLICE-113: Root PWA válido — `COMPANION_WEB_ROOT` exige `index.html`, fallback a build detectado, diálogo QR bloqueado sin PWA.
- SLICE-112: E2E companion tres flujos — scan LAN a búsqueda venta, recordScan ingreso/conteo, cierre tanda HTTPS 106–112.
- SLICE-111: Estado celular companion en POS — fases none/sessionOnly/live, chip, desconectar sesión LAN.
- SLICE-110: PWA companion cámara opcional — `mobile_scanner`, mismo `sendScan`, dedup 400 ms, degradación sin visor vacío.
- SLICE-109: Companion LAN HTTPS — TLS local, CA descargable, IP activa en QR, puerto 8765.
- SLICE-108: PWA companion pantalla simple — auto-pair, modo en español, ingreso manual sin cámara.
- SLICE-107: Enlace corto companion QR — `GET /c/{code}` → 302 PWA, `ResolveCompanionShortLink`, QR sin query.
- SLICE-106: Decisiones companion HTTPS — DEC-059…062, doc 23c, slices 107–112 pendientes de Plan.
- SLICE-105: Cierre Bloque B companion WiFi — `ci-local` + `companion_web`, acta §15, SC-105.
- SLICE-96…104: Companion LAN — pairing core, `CompanionLanServer`, QR POS, `companion_web` PWA, e2e vender/ingreso/conteo, BLE fuera del default Windows.
- SLICE-95: Gate R4-B companion web WiFi — RF-098, DEC-056…058, doc 22/23b, plan SLICE-95…105.

- SLICE-94: Cierre Bloque A (operación y productos), `ci-local.ps1` verde, acta §14, doc 21 cerrado, SC-094.

- SLICE-93: Factura electrónica en checkout (RF-097), tipo DTE 33, receptor RUT/razón social, UI `CheckoutPanel`, Drift v23, NC referencia 33, SC-093.

- SLICE-92: Nota de crédito electrónica core, `IssueCreditNote`, DTE tipo 61, Drift v22, cola NC, cambio con `creditNoteId`, SC-092.

- SLICE-91: UI cambio mostrador, `GetSaleProductExchangeContext`, `ProductExchangeScreen`, menú y atajo en ventas del turno, SC-091.

- SLICE-90: Cambio de producto core, `RegisterProductExchange`, permiso `cambiarProducto`, Drift v21, SC-090.

- SLICE-89: UI conteo por escaneo en Cierre inventario, cableo `ScanSessionService` con Drift, SC-088-SCAN-UI.

- SLICE-88: Confirmar conteo inventario desde sesión `countScan`, `ConfirmInventoryCountScan`, `confirm-count`, SC-088-SCAN.

- SLICE-87: UI ingreso por escaneo en StockReceiptScreen, `ScanSessionService` en composition, SC-087-UI.

- SLICE-86: Confirmar ingreso desde sesión receiptScan (RF-085), `ConfirmStockReceiptScan`, idempotency.

- SLICE-85: Gate R4-A Bloque A, RF-094 sesión escaneo, `ScanSessionService`, DEC-052…055, `23-gate-r4-a-respuestas.md`.

- SLICE-84: Nuevo producto desde Stock de productos (RF-091), `canCreateProduct`, `slice_84_stock_nuevo_producto.md`.

- SLICE-83: Cierre revisión intermedia piloto UX — `20c` cerrada, acta §13, `slice_83_cierre_revision_intermedia.md`.
- SLICE-82: Cambiar sesión y expiración RF-093 — `EndSession`, UI `Cambiar sesión`, DEC-050.
- SLICE-81: Export PDF etiquetas QR RF-092 — grilla A4 3×5 DEC-051, `qr_labels_pdf.dart`.
- SLICE-80: Retiro guía BLE en Vender — runbook-only, SC-080-01.
- SLICE-79: Lista stock productos RF-091 — `ListStoreProducts`, `ProductStockListScreen`, botón PRODUCTOS.
- SLICE-78: Entradas credenciales/RUT — normalización ñ, `RutChile.formatAsUserTypes`, formatters UI.

- SLICE-77: Cierre revisión 2 — acta §12, plan R2 cerrado, push `origin/main`, `slice_77_revision_2_cierre.md`; SLICE-50 BLE sigue ABIERTO.
- SLICE-76: UI menú operación según plantilla y rol RF-089, `PosMenuPolicy` en Vender, panel cobro según plantilla, `SaleService` con `storeRepository` Drift, `slice_76_pos_menu_template.md`.
- SLICE-75: UI shell Atria (tema morado/naranja, Vender dos paneles, panel de cobro), `slice_75_ui_shell_atria.md`; menú plantilla → SLICE-76.
- SLICE-74: UI auditoría rango/categoría RF-086 y cierre inventario RF-088, cableo `InventoryService` en app, `slice_74_ui_auditoria_inventario.md`.
- SLICE-73: UI ingreso guía/lote RF-085 y stock insights RF-087, menú Operación, `slice_73_ui_stock_ingreso.md`.
- SLICE-72: UI código vendedor en checkout RF-084, `CollaboratorService` en app, `slice_72_ui_codigo_vendedor.md`.
- SLICE-71: UI carrito editable RF-082, controles cantidad/quitar en Vender, `slice_71_ui_carrito_editable.md`.
- SLICE-70: UI usuarios RF-080, `ListUsers`/`UpdateUser`, API-006 list/update, `slice_70_ui_usuarios.md`.
- SLICE-69: Modelo plantilla Atria POS RF-089, API-007 pos-template, Drift v20 `pos_template_id`, `slice_69_modelo_plantilla_atria.md`.
- SLICE-68: Cierre inventario RF-088, API-004 preview/closes, Drift v19, `slice_68_cierre_inventario.md`.
- SLICE-67: Stock insights RF-087, API-008 stock-insights, Drift v18 `low_stock_threshold`, `slice_67_stock_insights.md`.
- SLICE-66: Auditoría rango/categoría RF-086, API-009 `from`/`to`/`categories`, Drift v17, `slice_66_auditoria_rango_categoria.md`.
- SLICE-65: Ingreso existencias con guía/lote RF-085, API stock-receipts, Drift v16, `slice_65_ingreso_stock_guia_lote.md`.
- SLICE-64: Código vendedor obligatorio en checkout RF-084, Drift v15, `slice_64_seller_code_venta.md`.
- SLICE-63: Planilla colaboradores RF-083, API-011, Drift v14, DEC-049, `slice_63_planilla_colaboradores.md`.
- SLICE-62: Carrito editable RF-082 — auth `vender` en API-002, `cart_auth_test`, `slice_62_carrito_editable.md`.
- SLICE-61: Permisos heredados RF-081, RoleCapabilities, DEC-048, `slice_61_permisos_heredados.md`.
- SLICE-60: Perfil usuario RF-080 — UUID, username login, credenciales sin ñ, Drift v13, DEC-047, `slice_60_perfil_usuario.md`.
- SLICE-59: Plan revisión 2 — `docs/20-plan-revision-2-atria-pos.md` (Gate R2, R2-A/B, SLICE-59…75); `docs/20b-esbozo-revision-3.md`; índices README/AGENTS/13/10/19; `slice_59_gate_revision_2.md`.
- SLICE-58: Repo org — `atriasolutions/AtriaPOS`; DEC-046; runbook §org; archivar `mmb21894-ux/atria-pos`; `slice_58_migracion_org_atriapos.md`.
- SLICE-57: Sin nombres propios — DEC-045; `check-no-person-names.ps1`; CI; limpieza evidencia/tests; `slice_57_sin_nombres_persona.md`.
- SLICE-56: Identidad técnica — `kAppName` Atria POS; barrel `atria_pos_core.dart`; BLE `Atria-POS`; BD `resolveSqlitePath`; `slice_56_atria_pos_identidad_tecnica.md`.
- SLICE-55: Marca **Atria POS** — DEC-044; repo canónico `mmb21894-ux/atria-pos`; [PR #1](https://github.com/mmb21894-ux/atria-pos/pull/1); runbook migración; `slice_55_atria_pos_marca_repo.md`.
- SLICE-54: Cierre revisión 1 — fecha/operador piloto; [PR #10](https://github.com/mmb21894-ux/pos-barrio-segmento-d/pull/10) → `main` `248fbbb`; acta §10; `slice_54_revision_1_cierre.md`.
- SLICE-53: Piloto tienda demo — evidencia `tienda-piloto-evidencia` **PARCIAL**; SC-028-03; SLICE-50 BLE pendiente; acta §9.
- SLICE-52: Central BLE Windows — `flutter_blue_plus_windows`, `companionPairingMatches`, anuncio companion por service data; SC-011-BLE-03; SLICE-50 sin cerrar.
- SLICE-51: Acta backlog — SLICE-50 ABIERTO (piloto diferido); `main` `2f10165`; `slice_51_acta_backlog.md`; acta §8.
- SLICE-49: Integración `main` — merge PR #6/#7/#8; `slice_49_integracion_main.md`; acta y `pr-merge-evidence` alineados (`main` `2f10165`).
- SLICE-48: Pre-piloto BLE — `scanner_companion` en CI local/GitHub; `ble-piloto-dia-cero.md`, `slice_48_ble_pre_pilot.md`; SC-011-BLE-01 sigue PREPARADO.
- SLICE-47: Acta post-tag — `19-revision-progreso-20251120.md`, `slice_47_acta_post_tag.md`, reporte y higiene ramas.
- SLICE-46: Hito tag `mvp-2026-11` en `main` `ddd071e` (PR #5); `slice_46_mvp_tag.md`; pendientes BLE/Gate 2 documentados.
- SLICE-45: Gate 2 parcial — ADRs DEC-004/005/011/012; `slice_45_gate2_dec.md`; doc 16/17 retroactivo; DEC-034 alineado.
- SLICE-44: Piloto BLE documental — `slice_44_ble_pilot.md`, handoff SC-011-BLE-01; evidencia **PREPARADO**; `analysis_options` monorepo companion.
- SLICE-43: Cierre — PR #2 MERGED; main `6032997`; docs alineados post-merge.
- Revisión progreso MVP — [`docs/19-revision-progreso-20251119.md`](19-revision-progreso-20251119.md); evidencia PR **MERGED**; SC-030-02 ✅.
- SLICE-42: Merge PR #1 a `main` (`20dad83`); CI GitHub verde documentado.
- SLICE-41: Evidencia PR **ABIERTO** SC-030-01 — https://github.com/mmb21894-ux/pos-barrio-segmento-d/pull/1 (repo `pos-barrio-segmento-d`).
- SLICE-40: Handoff PR operador — checklist `slice-40-operador-pr-checklist.md`; SC-030-01 pendiente URL del PR.
- SLICE-39: Ejecutar PR — kit título **0-38**, reintento SC-030; bloqueado sin `gh`/remoto en sesión agente; evidencia SLICE-39.
- SLICE-38: Ejecutar PR — kit merge slices **0-37**, reintento SC-030; bloqueado sin `gh`/remoto; evidencia SLICE-38 en `pr-merge-evidence.md`.
- SLICE-37: Piloto certificación SII SC-080-03 — evidencia **CERRADO**, Gate 0, rollback fake; folio/`sale_id` en bitácora local.
- SLICE-36: Diagnóstico pruebas pre–próximo slice — `docs/18-diagnostico-pruebas.md`, cobertura core 81,2 %, recomendación SC-080-03 operativo.
- SLICE-35: Copiar `sale_id` post-checkout para piloto SII; SC-080-ASSIST-UI-02; SC-080-03 sigue manual.
- SLICE-34: Ejecutar PR — reintento SC-030, kit merge título `0-33`, `slice_34_merge_pr_abierto.md`; bloqueado sin `gh`/remoto.
- SLICE-33: Asistencia piloto SII — `sale_id` en diálogo post-checkout, guías y runbooks; SC-080-ASSIST-UI-01; SC-080-03 manual.
- SLICE-32: Ejecutar PR — reintento SC-030, kit merge título `0-31`, `slice_32_merge_pr_abierto.md`; bloqueado sin `gh`/remoto.
- SLICE-31: Cierre PR — reintento integración, título `0-30` en kit merge, aceptación `slice_31_pr_cierre.md`; SC-030 sigue abierto sin `gh`/remoto.
- SLICE-30: Ejecutar PR — `github-remote-setup.md`, intento integración; SC-030 (PR abierto pendiente de `gh`/remoto).
- SLICE-29: Alineación kit merge — título PR slices 0–28, `runbooks/pr-merge-evidence.md`, SC-029-01/02.
- SLICE-28: Índice tienda piloto — `runbooks/tienda-piloto-indice.md`, evidencia agregada, SC-028-01/02; enlaces desde BLE/SII y kit merge.
- SLICE-27: Prep piloto BLE — `runbooks/ble-piloto-indice.md`, guía en Vender (`scanner_pilot_guide`), SC-011-PREP-01/ UI-01; SC-011-BLE-01 sigue manual.
- SLICE-26: Hito merge MVP — `scripts/ci-local.ps1`, `runbooks/pr-body-mvp.md`, runbook merge al día (slices 0–25), SC-026-01/02; PR a `main` sigue manual.
- SLICE-25: Prep piloto SII — `runbooks/sii-piloto-indice.md`, guía en pantalla certificado (`certificate_pilot_guide`), SC-080-PREP-01/ UI-01; SC-080-03 sigue manual.
- SLICE-24: Hito integración — `runbooks/merge-mvp-hito.md`, reporte MVP al día (slices 15–23, API-009/010), SC-024-01/02.
- SLICE-23: RF-041 — mensaje UI sin turno (`close_shift_no_open_message`), SC-041-UI-03.
- SLICE-22: Tests Drift para reporte diario y auditoría (SC-060-02 / SC-070-01 adapters).
- SLICE-21: RF-003 — `GetCertificateStatus`, `FiscalService` (API-010), pantalla certificado SII, SC-003-01 / SC-003-UI-01/02.
- SLICE-20: RF-070 — `confirmedByUserId`, `GetAuditTrail` (API-009), pantalla auditoría del día, SC-070-01 / SC-070-UI-01/02.
- SLICE-19: RF-002 — pantalla nuevo usuario (solo dueño), menú operación, SC-002-UI-01/02.
- SLICE-18: BLE GATT end-to-end — `scan_payload_codec`, `BleCentralScannerIngress`, UI pareo en Vender, companion `ble_peripheral` + NOTIFY; DEC-018.
- SLICE-15–17: hora SHOA (`TrustedClock`, `clock_state` v10), QR producto (v11), companion `scanner_companion`, ingress BLE, reloj UI.
- SLICE-14: RF-060 — `ReportService` (API-008), ventas del día en app, SC-060-02 / SC-060-UI-01.
- SLICE-13: RF-010 — pantalla nuevo producto, menú operación, SC-010-UI.
- SLICE-12: RF-001 — tabla `stores`, `StoreService` API-007, onboarding app, emisor DTE desde tienda.
- SLICE-11: operación diaria en UI — cierre caja, cola DTE, ajuste stock; menú operación; CI GitHub Actions (DEC-033); matriz `12b`.
- SLICE-10 UI: pantalla ventas del turno, anulación supervisor, `ListShiftSales`, SC-032-UI-01.
- SLICE-10: `VoidSale`, `Permission.anularVenta`, API `POST .../void`, drift `sales.status` v8, SC-032.
- SLICE-8 Fase B: `SiiLiveDteGateway`, `HttpSiiTransport`, folios CAF (`dte_folio_counters` v7), SC-080-04/05.
- SLICE-8 Fase A: `SiiCertReplayDteGateway`, `CertificateStore`, runbook cert SII; cert live pendiente (Fase B).
- SLICE-7: roles y PIN — `AuthService` (API-006), matriz RF-002 en casos de uso, tabla `users` drift v6, login en app.
- SLICE-6: app Flutter — Drift local-first, turno → venta → cobro con `dteStatus`, integration_test SC-060-01.
- SLICE-5: DTE fake — `DteGateway`, `FakeDteGateway`, cola `DteQueueRepository`, checkout con `dteStatus`/`folio`, API-005 `DteService`, drift schema v5 (`dte_queue`, columnas DTE en `sales`).
- Contrato API: tests de errores HTTP en `packages/core/test/api/*` (SC-010/021/031/040/041).
- SLICE-4: turno — `OpenShift`, `CloseShift`, `ShiftService` (API-003); checkout exige turno; drift schema v4.
- SLICE-3: ventas — carro, checkout, `SaleService` (API-004 sin DTE), `DriftSaleRepository` schema v3.
- SLICE-2: inventario — `GetProductStock`, `AdjustStock`, `InventoryService` (API-004), `stock_movements` drift.
- SLICE-1: catálogo — dominio `Product`, `CreateProduct`, `SearchProducts`, `ProductService` (API-001).
- Tests SC-010/011 en `packages/core`; acceptance `test/acceptance/slice_01_catalogo.md`.
- `DriftProductRepository` + tabla `products` en `packages/adapters`.
- Gate 2 mínimo catálogo: DEC-002/003/006–010/016–017, DDL `08b`.
- SLICE-0: monorepo `apps/pos_app`, `packages/core`, `packages/adapters`.
- Smoke tests en `core` y `adapters`.
- App Flutter pantalla «POS barrio — SLICE-0» enlazada a `package:core`.
- README operativo y DEC-001 (monorepo manual).