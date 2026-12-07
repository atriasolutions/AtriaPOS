# 10 — Plan de entregas (vertical slices)

Cada slice entrega valor demostrable y tests verdes.

| Slice | ID | Objetivo | RF principal | DoD |
|-------|-----|----------|--------------|-----|
| 0 | SLICE-0 | Repo Git, `packages/core` vacío, CI local | — | `dart test` corre; docs en `docs/` |
| 1 | SLICE-1 | Producto + búsqueda | RF-010, RF-011 | API-001 tests verdes |
| 2 | SLICE-2 | Inventario consulta y ajuste | RF-020, RF-021 | API-004 tests verdes |
| 3 | SLICE-3 | Carro + confirmar venta (sin DTE) | RF-030, RF-031 parcial | Stock y totales |
| 4 | SLICE-4 | Turno y cierre caja | RF-040, RF-041 | No checkout sin turno |
| 5 | SLICE-5 | DTE fake + estados | RF-050, RF-051 | PENDIENTE vs EMITIDA |
| 6 | SLICE-6 | App Flutter POS mínima | RF-030 UI | 1 flujo e2e smoke |
| 7 | SLICE-7 | Roles + PIN | RF-002 | Matriz permisos |
| 8 | SLICE-8 | Certificación SII | RF-003, RF-050 real | Ambiente cert OK |
| 10 | SLICE-10 | Anulación venta del día | RF-032 | Stock revertido; caja excluye anuladas |
| 11 | SLICE-11 | Operación supervisor + CI | RF-041, RF-051, RF-021 UI | Cierre/cola/ajuste en app; workflow verde |
| 12 | SLICE-12 | Alta de tienda | RF-001 | Bootstrap dueño; emisor desde DB |
| 13 | SLICE-13 | Catálogo en UI | RF-010, RF-012 | Crear producto en app |
| 14 | SLICE-14 | Reporte ventas del día | RF-060 | API-008; pantalla supervisor |
| 15 | SLICE-15 | Hora SHOA en UI y eventos | RNF-040 | TrustedClock, reloj esquina |
| 16 | SLICE-16 | QR por producto | RF-010/011 | qr_payload + imagen |
| 17 | SLICE-17 | Escáner companion BLE | RNF-041 | `scanner_companion` + ingress |
| 18 | SLICE-18 | BLE GATT companion→POS | RNF-041 | Codec, `BleCentralScannerIngress`, NOTIFY |
| 19 | SLICE-19 | Usuarios en UI | RF-002 | Dueño crea cajero/supervisor |
| 20 | SLICE-20 | Auditoría del día | RF-070 | API-009; `confirmedByUserId`; pantalla supervisor |
| 21 | SLICE-21 | Estado certificado SII | RF-003 | API-010; menú supervisor/dueño; sin carga .pfx en app |
| 22 | SLICE-22 | Drift reportes y auditoría | RF-060, RF-070 | Tests adapters SC-060-02 / SC-070-01 |
| 23 | SLICE-23 | Cierre sin turno en UI | RF-041 | SC-041-UI-03; Key `close_shift_no_open_message` |
| 24 | SLICE-24 | Hito merge MVP | — | Runbook PR; reporte/README; suites verdes locales |
| 25 | SLICE-25 | Prep piloto SII | RF-003 | Índice runbooks; guía UI; SC-080-PREP; SC-080-03 sigue manual |
| 26 | SLICE-26 | Hito merge MVP | — | `ci-local.ps1`, `pr-body-mvp.md`; SC-026; listo para PR (merge manual) |
| 27 | SLICE-27 | Prep piloto BLE | RNF-041 | Índice runbooks; guía UI Vender; SC-011-PREP; SC-011-BLE-01 manual |
| 28 | SLICE-28 | Índice tienda piloto | — | `tienda-piloto-indice.md` + evidencia; SC-028; pilotos hijos manual |
| 29 | SLICE-29 | Alineación kit merge | — | PR título 0–28; `pr-merge-evidence.md`; SC-029; merge manual |
| 30 | SLICE-30 | Ejecutar PR MVP | — | push + `gh pr create`; SC-030; merge manual |
| 31 | SLICE-31 | Cierre PR MVP | — | Reintento SC-030; evidencia ABIERTO; título 0-30; sin merge |
| 32 | SLICE-32 | Ejecutar PR SC-030 | — | Push; `gh pr create` 0-31; SC-030; sin merge |
| 33 | SLICE-33 | Asistencia piloto SII | RF-003 | UI `sale_id` post-checkout; SC-080-ASSIST-UI-01; SC-080-03 manual |
| 34 | SLICE-34 | Ejecutar PR SC-030 | — | Push; `gh pr create` 0-33; SC-030; sin merge |
| 35 | SLICE-35 | Copiar sale_id piloto | RF-003 | SC-080-ASSIST-UI-02; SC-080-03 manual |
| 36 | SLICE-36 | Diagnóstico pruebas | — | Informe doc 18; cobertura core; recomendación próximo slice |
| 37 | SLICE-37 | Piloto cert SII | RF-003 | SC-080-03 evidencia **CERRADO**; rollback fake |
| 38 | SLICE-38 | Ejecutar PR MVP | — | Push + `gh pr create` 0-37; SC-030-01 ABIERTO si remoto+gh OK |
| 39 | SLICE-39 | Ejecutar PR MVP | — | Reintento título **0-38**; SC-030-01 ABIERTO si remoto+gh en sesión activa |
| 40 | SLICE-40 | Cierre PR operador | — | Checklist handoff; SC-030-01 ABIERTO al registrar URL |
| 41 | SLICE-41 | Registrar PR | — | SC-030-01 ABIERTO; PR #1 en `pos-barrio-segmento-d` |
| 42 | SLICE-42 | Merge MVP `main` | — | PR #1 MERGED; evidencia + acta [`19-revision-progreso-20251119.md`](19-revision-progreso-20251119.md) |
| 43 | SLICE-43 | Alinear `main` post-merge | — | PR #2 MERGED; `main` `6032997`; backlog §8 acta |
| 44 | SLICE-44 | Piloto BLE documental | RNF-041 | Acceptance SC-011-BLE-01; handoff evidencia **PREPARADO**; SC-011-BLE-01 manual hasta CERRADO |
| 45 | SLICE-45 | Gate 2 DEC retroactivos | — | ADR DEC-004/005/011/012; doc 16/17 parcial; sin cambio checkout |
| 46 | SLICE-46 | Tag MVP `mvp-2026-11` | — | PR #5 merge 44–45; tag en `main` `ddd071e`; acceptance SC-046 |
| 47 | SLICE-47 | Acta post-tag | — | `19-revision-progreso-20251120.md`; reporte/evidencia; higiene ramas doc |
| 48 | SLICE-48 | Pre-piloto BLE | RNF-041 | Companion en CI; `ble-piloto-dia-cero.md`; SC-011-BLE-01 manual hasta CERRADO |
| 49 | SLICE-49 | Integración main 47–48 | — | PR #6/#7/#8 MERGED; acta/evidencia; tag sin mover |
| 50 | SLICE-50 | Piloto BLE evidencia | RNF-041 | **ABIERTO** — SC-011-BLE-01; evidencia CERRADO en hardware |
| 51 | SLICE-51 | Acta backlog | — | `main` `2f10165`; SLICE-50 ABIERTO explícito; §8 acta |
| 52 | SLICE-52 | Central BLE Windows | RNF-041 | `flutter_blue_plus_windows`; SC-011-BLE-03; companion service data; smoke manual; SC-011-BLE-01 sigue abierto |
| 53 | SLICE-53 | Piloto tienda demo | RF-030/031 | Demo fake ✅; SC-028-03 **CERRADO** vía R10 DEC-074 |
| 54 | SLICE-54 | Cierre revisión 1 | — | Evidencia operador; PR 52–53 → `main`; acta §10; plan R2 en doc 20 |
| 55 | SLICE-55 | Marca Atria POS + repo | — | DEC-044; README/AGENTS; runbook migración; push `atria-pos` |
| 56 | SLICE-56 | Identidad técnica Atria POS | — | kAppName, BLE, BD, barrel `atria_pos_core.dart` |
| 57 | SLICE-57 | Higiene sin nombres propios | — | DEC-045; `check-no-person-names`; CI |
| 58 | SLICE-58 | Migración org AtriaPOS | — | DEC-046; mirror; archivar atria-pos personal |
| 9 | SLICE-9 | Integración terminal pago | — | **N/A** — diferido explícito; no bloquea slices 43+ |

## Revisión 2 (Atria POS)

Detalle: [`20-plan-revision-2-atria-pos.md`](20-plan-revision-2-atria-pos.md). **Gate R2** (SLICE-59) antes de código R2. SLICE-50 BLE **paralelo**, no bloquea.

| # | Slice | Fase | Resumen | RF prop. | DoD resumido |
|---|-------|------|---------|----------|--------------|
| 59 | SLICE-59 | Gate | Gate R2 + plan R2 | — | Checklist §3 doc 20; `slice_59_gate_revision_2.md` ✅ |
| 60 | SLICE-60 | R2-A | Perfil usuario; credenciales sin ñ | RF-080 | Tests dominio/auth ✅ |
| 61 | SLICE-61 | R2-A | Permisos heredados | RF-081 | `auth_policy_test` ✅ |
| 62 | SLICE-62 | R2-A | Carrito editable (roles venta) | RF-082 | API carrito verde ✅ |
| 63 | SLICE-63 | R2-A | Planilla colaboradores | RF-083 | CRUD + persistencia ✅ |
| 64 | SLICE-64 | R2-A | Código vendedor en venta | RF-084 | checkout trazable ✅ |
| 65 | SLICE-65 | R2-A | Ingreso stock + guía/lote | RF-085 | inventario + auditoría ✅ |
| 66 | SLICE-66 | R2-A | Auditoría rango/categoría | RF-086 | extiende RF-070 ✅ |
| 67 | SLICE-67 | R2-A | Stock insights | RF-087 | queries reporte ✅ |
| 68 | SLICE-68 | R2-A | Cierre inventario | RF-088 | caso de uso ✅ |
| 69 | SLICE-69 | R2-A | Modelo plantilla Atria POS | RF-089 | config dominio ✅ |
| 70 | SLICE-70 | R2-B | UI usuarios | RF-080 | SC-*-UI-01 ✅ |
| 71 | SLICE-71 | R2-B | UI carrito | RF-082 | SC-*-UI-01 ✅ |
| 72 | SLICE-72 | R2-B | UI código vendedor | RF-084 | SC-*-UI-01 ✅ |
| 73 | SLICE-73 | R2-B | UI stock / ingreso | RF-085, RF-087 | SC-*-UI-01 ✅ |
| 74 | SLICE-74 | R2-B | UI auditoría / inventario | RF-086–088 | SC-*-UI-01 ✅ |
| 75 | SLICE-75 | R2-B | UI shell Atria (tema, Vender) | — | SC-075-UI-* ✅ |
| 76 | SLICE-76 | R2-B | UI menú plantilla | RF-089 | SC-076-UI-* ✅ |
| 77 | SLICE-77 | Cierre | Cierre revisión 2 + push `main` | — | SC-077-* ✅ |

## Revisión intermedia piloto UX (post-R2)

Detalle: [`20c-plan-revision-intermedia-operacion.md`](20c-plan-revision-intermedia-operacion.md). SLICE-50 BLE **paralelo**, no bloquea.

| # | Slice | Fase | Resumen | RF prop. | DoD resumido |
|---|-------|------|---------|----------|--------------|
| 78 | SLICE-78 | R-INT | Entradas ñ/RUT | RF-080 | SC-078-* ✅ |
| 79 | SLICE-79 | R-INT | Lista stock productos | RF-091 | SC-079-* ✅ |
| 80 | SLICE-80 | R-INT | Retiro guía BLE Vender | RNF-041 | SC-080-* ✅ |
| 81 | SLICE-81 | R-INT | PDF etiquetas QR | RF-092 | SC-081-* ✅ |
| 82 | SLICE-82 | R-INT | Cambiar / expirar sesión | RF-093 | SC-082-* ✅ |
| 83 | SLICE-83 | Cierre | Cierre revisión intermedia | — | SC-083-* ✅ |
| 84 | SLICE-84 | R-INT | Nuevo producto desde stock | RF-091 | SC-084-* ✅ |

## Revisión siguiente — dos bloques

| Bloque | Plan | Slices | Estado |
|--------|------|--------|--------|
| **A** — Operación y productos (scanner-first) | [`21-plan-revision-operacion-productos.md`](21-plan-revision-operacion-productos.md) | SLICE-85…94 | **Cerrado** SLICE-94 |
| **B** — Companion web | [`22-plan-companion-web.md`](22-plan-companion-web.md) | SLICE-95…105 | Gate R4-B ✅ — ver abajo |

Respuestas Gate A: [`23-gate-r4-a-respuestas.md`](23-gate-r4-a-respuestas.md). Gate B: [`23b-gate-r4-b-respuestas.md`](23b-gate-r4-b-respuestas.md).

| # | Slice | Fase | Resumen | RF | DoD resumido |
|---|-------|------|---------|-----|--------------|
| 85 | SLICE-85 | R4-A | Contrato sesión escaneo | RF-094 | SC-085-* ✅ |
| 86 | SLICE-86 | R4-A | Confirmar ingreso desde sesión | RF-085 | SC-086-* ✅ |
| 87 | SLICE-87 | R4-A | UI ingreso escaneo | RF-085 | SC-087-UI-* ✅ |
| 88 | SLICE-88 | R4-A | Conteo inventario escaneo (core) | RF-088 | SC-088-SCAN-* ✅ |
| 89 | SLICE-89 | R4-A | UI conteo escaneo | RF-088 | SC-088-SCAN-UI-* ✅ |
| 90 | SLICE-90 | R4-A | Cambio producto core | RF-095 | SC-090-* ✅ |
| 91 | SLICE-91 | R4-A | UI cambio mostrador | RF-095 | SC-091-UI-* ✅ |
| 92 | SLICE-92 | R4-A | Nota de crédito | RF-096 | SC-092-* ✅ |
| 93 | SLICE-93 | R4-A | Factura | RF-097 | SC-093-* ✅ |
| 94 | SLICE-94 | Cierre | Cierre bloque A | — | SC-094-* ✅ |

### Bloque B — companion web WiFi

| # | Slice | Fase | Resumen | RF | DoD resumido |
|---|-------|------|---------|-----|--------------|
| 95 | SLICE-95 | R4-B | Gate companion LAN | RF-098 | SC-095-* ✅ |
| 95b | SLICE-95b | R4-B | Spike cámara HTTP | RNF-041 | Runbook ✅ (manual piloto) |
| 96 | SLICE-96 | R4-B | Emparejamiento core | RF-098 | SC-096-* ✅ |
| 97 | SLICE-97 | R4-B | Servidor HTTP LAN | RF-098 | SC-097-* ✅ |
| 98 | SLICE-98 | R4-B | WebSocket ingress | RF-098 | SC-098-* ✅ |
| 99 | SLICE-99 | R4-B | QR POS + arranque | RF-098 | SC-099-* ✅ |
| 100 | SLICE-100 | R4-B | PWA companion | RF-098 | SC-100-* ✅ |
| 101 | SLICE-101 | R4-B | E2E vender | RF-098 | SC-101-* ✅ |
| 102 | SLICE-102 | R4-B | E2E ingreso scan | RF-085 | SC-102-* ✅ |
| 103 | SLICE-103 | R4-B | E2E conteo scan | RF-088 | SC-103-* ✅ |
| 104 | SLICE-104 | R4-B | Deprecar BLE default | RNF-041 | SC-104-* ✅ |
| 105 | SLICE-105 | Cierre | Cierre bloque B | — | SC-105-* ✅ |

### Companion HTTPS (post Bloque B)

Decisiones en [23c](23c-companion-https-respuestas.md). Cada slice 107–112 se abre en Plan y solo pasa a Agent tras confirmación.

| # | Slice | Fase | Resumen | RF | DoD resumido |
|---|-------|------|---------|-----|--------------|
| 106 | SLICE-106 | Docs | Decisiones HTTPS | RF-098 | DEC-059…062 ✅ |
| 107 | SLICE-107 | Adapters | Enlace corto `/c/{codigo}` | RF-098 | SC-107-* ✅ |
| 108 | SLICE-108 | PWA | Pantalla simple | RF-098 | SC-108-* ✅ |
| 109 | SLICE-109 | Adapters | HTTPS + CA instalable | RF-098 | SC-109-* ✅ |
| 110 | SLICE-110 | PWA | Cámara o manual | RF-098 | SC-110-* ✅ |
| 111 | SLICE-111 | POS | Estado celular conectado | RF-098 | SC-111-* ✅ |
| 112 | SLICE-112 | E2E | Vender, ingreso y conteo | RF-098 | SC-112-* ✅ |
| 113 | SLICE-113 | POS | Root PWA válido + QR bloqueado | RF-098 | SC-113-* ✅ |
| 114 | SLICE-114 | POS | TLS IP del QR + hint CA | RF-098 | SC-114-* ✅ |
| 115 | SLICE-115 | Ops | Smoke PC + acta piloto | RF-098 | SC-115-* ✅ |
| 116 | SLICE-116 | Docs | DEC app Android LAN | RF-098 | DEC-063 ✅ |
| 117 | SLICE-117 | App | Parser enlace `/c/{codigo}` | RF-098 | SC-117-* ✅ |
| 118 | SLICE-118 | App | Cliente pair + WebSocket | RF-098 | SC-118-* ✅ |
| 119 | SLICE-119 | App | Pantalla Conectar LAN | RF-098 | SC-119-* ✅ |
| 120 | SLICE-120 | App | Cámara de productos + dedup | RF-098 | SC-120-* ✅ |
| 121 | SLICE-121 | App | Integración servidor + APK | RF-098 | SC-121-* ✅ |
| 122 | SLICE-122 | App | Leer QR del POS en Conectar | RF-098 | SC-122-01 ✅ |
| 123 | SLICE-123 | App | Permiso de cámara y error en español | RF-098 | SC-123-* ✅ |
| 124 | SLICE-124 | App | ProGuard release cámara ML Kit | RF-098 | SC-124-02 ✅ SC-124-01 manual |
| 125 | SLICE-125 | App | Un solo pop al leer QR del POS | RF-098 | SC-125-01 ✅ |
| 126 | SLICE-126 | POS | IP fresca al generar QR | RF-098 | SC-126-01 ✅ |
| 127 | SLICE-127 | POS | IP e interfaz en diálogo QR | RF-098 | SC-127-* ✅ |
| 128 | SLICE-128 | POS | Score multi-NIC Ethernet/WiFi | RF-098 | SC-128-01 ✅ |
| 129 | SLICE-129 | POS | Aviso cert vs IP sin hot-reload | RF-098 | SC-129-01 ✅ |
| 130 | SLICE-130 | POS | Un Future por diálogo QR | RF-098 | SC-130-01 ✅ |
| 131 | SLICE-131 | App | Un envío por toque Escanear | RF-098 | SC-131-* ✅ |
| 132 | SLICE-132 | App | Aterrizaje en visor al conectar | RF-098 | SC-132-* ✅ |
| 135 | SLICE-135 | App | Layout visor: botón ancho y deshabilitado | RF-098 | SC-135-* ✅ |
| 133 | SLICE-133 | App | Copy de caja + enlace en Pegar enlace | RF-098 | SC-133-* ✅ |
| 134 | SLICE-134 | App | Íconos Material en acciones | RF-098 | SC-134-* ✅ |
| 136 | SLICE-136 | App | Más opciones + runbook armed | RF-098 | SC-136-* ✅ |
| 137 | SLICE-137 | PWA | Cámara armed (confirmar Escanear) | RF-098 | SC-137-* ✅ |
| 138 | SLICE-138 | App | Código manual en visor Android | RF-098 | SC-138-* ✅ |
| 139 | SLICE-139 | Docs | Brief UX v2 companion Android | RF-098 | SC-139-DOC-01 ✅ |
| 140 | SLICE-140 | App | Layout desconectado (CTA inferior) | RF-098 | SC-140-* ✅ |
| 141 | SLICE-141 | App | Layout conectado (En la caja) | RF-098 | SC-141-* ✅ |
| 142 | SLICE-142 | App | Shell LAN sin push al visor | RF-098 | SC-142-* ✅ |
| 143 | SLICE-143 | Ops | Piloto UX v2 + runbook | RF-098 | SC-143-UI-01 manual |
| 144 | SLICE-144 | POS | Pausa código vendedor en cobro | RF-084 | SC-144-* ✅ |
| 145 | SLICE-145 | Core | Medios débito y crédito (registro) | RF-031 | SC-145-* ✅ |
| 146 | SLICE-146 | POS | Medios de pago tras el documento | RF-031 | SC-146 ✅ |
| 147 | SLICE-147 | POS | Efectivo con monto y vuelto | RF-031 | SC-147 ✅ |
| 148 | SLICE-148 | POS | Botón Cobrar | RF-031 | SC-148 ✅ |
| 149 | SLICE-149 | Core | Receptor factura con 8 campos | RF-097 | SC-149 ✅ |
| 150 | SLICE-150 | Core | Recordar receptor por RUT | RF-097 | SC-150-01 ✅ |
| 151 | SLICE-151 | POS | Formulario factura en checkout | RF-097 | SC-151 ✅ |
| 152 | SLICE-152 | Core | Estados contado / sin contar / diferencias | RF-088 | SC-152-* ✅ |
| 153 | SLICE-153 | Core | Cierre manual exige todo el catálogo | RF-088 | SC-153-* ✅ |
| 154 | SLICE-154 | POS | UI manual tres estados | RF-088 | SC-154-UI ✅ |
| 155 | SLICE-155 | POS | UI escaneo catálogo completo | RF-088 | SC-155-UI ✅ |
| 156 | SLICE-156 | POS | Kit táctil inventario (RNF-043) | RNF-043 | SC-156-01 ✅ |
| 157 | SLICE-157 | POS | UX cierre inventario accesible | RF-088 | SC-157-UI ✅ |
| 158 | SLICE-158 | POS | UX ingreso existencias táctil | RF-085 | SC-158-UI ✅ |
| 159 | SLICE-159 | POS | UX ajuste e insights táctil | RF-021, RF-087 | SC-159-UI ✅ |
| 160 | SLICE-160 | App/LAN | Nombre producto en ack de escaneo | RF-098 | SC-160-* ✅ |
| 161 | SLICE-161 | Docs | Gate R5 multi-rubro | RF-099 | SC-161-* ✅ |
| 162 | SLICE-162 | Core | Perfil operativo GET y merge | RF-099 | SC-162-* ✅ |
| 163 | SLICE-163 | Core | PATCH dueño y auditoría | RF-099 | SC-163-* ✅ |
| 164 | SLICE-164 | POS | Cableado checkout menú ingreso | RF-099 | SC-164-* ✅ |
| 165 | SLICE-165 | POS | UI configuración tienda | RF-099 | SC-165-UI ✅ |
| 166 | SLICE-166 | Core/POS | Flag Transbank y stub | RF-099 | SC-166-* ✅ |
| 167 | SLICE-167 | Core/POS | Caducidad en ingreso | RF-099 | SC-167-* ✅ |
| 168 | SLICE-168 | POS | Shell Opciones y UX cobro | — | SC-168-UI ✅ |
| 169 | SLICE-169 | Docs | Gate R6 operación comercial | — | SC-169-* ✅ |
| 170 | SLICE-170 | Core | Pago combinado (tests) | RF-031 | SC-170-* ✅ |
| 171 | SLICE-171 | POS | UI cobro combinado | RF-031 | SC-171-UI-* ✅ |
| 172 | SLICE-172 | Core | Movimientos caja turno | RF-042 | SC-172-* ✅ |
| 173 | SLICE-173 | POS | UI retiros/ingresos | RF-042 | SC-173-UI-* ✅ |
| 174 | SLICE-174 | Core | Cierre: medios y efectivo | RF-041 | SC-174-* ✅ |
| 175 | SLICE-175 | POS | UI cierre y resumen venta | RF-041 | SC-175-UI-* ✅ |
| 176 | SLICE-176 | Docs | Gate Ola 2 promos | — | SC-176-* ✅ |
| 177 | SLICE-177 | Core | Motor promociones | RF-033 | SC-177-* ✅ |
| 178 | SLICE-178 | POS | UI promociones | RF-033 | SC-178-UI-* ✅ |
| 179 | SLICE-179 | Core | Export CSV ventas | RF-062 | SC-179-* ✅ |
| 180 | SLICE-180 | POS | UI export contador | RF-062 | SC-180-UI-* ✅ |
| 181 | SLICE-181 | Core | Alertas stock bajo | RF-022 | SC-181-* ✅ |
| 182 | SLICE-182 | POS | UI alertas stock | RF-022 | SC-182-UI-* ✅ |
| 183 | SLICE-183 | Docs/Ops | Gate Transbank + runbook | — | SC-183-DOC-* ✅ |
| 184 | SLICE-184 | Core | Puerto terminal pago | RF-099 | SC-184-* ✅ |
| 185 | SLICE-185 | Adapters | Driver Transbank sandbox | RF-099 | SC-185-* ✅ |
| 186 | SLICE-186 | POS | UI cobro con terminal | RF-099 | SC-186-UI-* ✅ |
| 187 | SLICE-187 | Core/Docs | Presets rubro fase 2 | RF-099 | SC-187-* ✅ |
| 188 | SLICE-188 | POS | UI aplicar preset dueño | RF-099 | SC-188-UI-* ✅ |
| 189 | SLICE-189 | POS | Tema oscuro + preferencia local | RF-075 | SC-189-UI-* ✅ |
| 190 | SLICE-190 | Docs | Gate R7 catálogo barrio | RF-100 | SC-190-DOC-* ✅ |
| 191 | SLICE-191 | Core | Override barcodeRequired | RF-010, RF-099 | SC-191-* ✅ |
| 192 | SLICE-192 | Core | Preset negocio_barrio | RF-099 | SC-192-* ✅ |
| 193 | SLICE-193 | POS | UI alta producto barrio | RF-010 | SC-193-UI-* ✅ |
| 194 | SLICE-194 | Core/POS | Marca en SKU y búsqueda | RF-100 | SC-194-* ✅ |
| 195 | SLICE-195 | Core/POS | Categorías tienda + filtro Vender | RF-100 | SC-195-* ✅ |
| 196 | SLICE-196 | Core/POS | Ficha producto: últimas recepciones | RF-085 | SC-196-* ✅ |
| 197 | SLICE-197 | Core/POS | Umbral stock bajo en alta | RF-022 | SC-197-* ✅ |
| 198 | SLICE-198 | Docs | Gate companion HTML HTTP+foto | RF-098 | SC-198-DOC-* ✅ |
| 199 | SLICE-199 | POS/Adapters | Companion LAN HTTP default + QR | RF-098 | SC-199-* ✅ |
| 200 | SLICE-200 | Web | Cliente `companion_html` foto+decode | RF-098 | SC-200-* ✅ |
| 201 | SLICE-201 | Ops | Script, CI, runbook companion HTML | RF-098 | SC-201-* ✅ |
| 202 | SLICE-202 | Ops | Piloto companion HTML celular | RF-098 | SC-202 PILOT ✅ |
| 203 | SLICE-203 | Docs | Gate R8 operación tienda | RF-103–105 | SC-203-DOC ✅ |
| 204 | SLICE-204 | Core | Impresión comprobante caja | RF-103 | SC-204-* ✅ |
| 205 | SLICE-205 | POS | UI imprimir / reimprimir | RF-103 | SC-205-UI ✅ |
| 206 | SLICE-206 | Adapters | ESC/POS Windows | RF-103 | SC-206-* ✅ |
| 207 | SLICE-207 | Core/POS | Export backup dueño | RF-104 | SC-207-* ✅ |
| 208 | SLICE-208 | Core/POS | Restore backup | RF-104 | SC-208-* ✅ |
| 209 | SLICE-209 | POS | HID cuña Vender/alta | RF-105 | SC-209-UI ✅ |
| 210 | SLICE-210 | Docs | Gate R9 higiene/catálogo/plataforma | RF-106–109 borr. | SC-210-DOC ✅ |
| 211 | SLICE-211 | Core | Soft delete producto | RF-106 | SC-211-* ✅ |
| 212 | SLICE-212 | POS | UI ocultar SKU | RF-106 | SC-212-UI ✅ |
| 213 | SLICE-213 | Adapters | Cifrado DB reposo | RF-107, RNF-012 | SC-213-* ✅ |
| 214 | SLICE-214 | — | Auditoría mínima | RF-070 | N/A (DEC-038 gate) |
| 215 | SLICE-215 | Docs | Gate catálogo P2 + DEC-009 | RF-108/109 | SC-215-DOC ✅ |
| 216 | SLICE-216 | Core | Foto local SKU | RF-108 | SC-216-* ✅ |
| 217 | SLICE-217 | POS | Foto alta/Vender | RF-108 | SC-217-UI ✅ |
| 218 | SLICE-218 | Core | Peso/dimensiones ficha | RF-109 | SC-218-* ✅ |
| 219 | SLICE-219 | Core | Stock por lote | RF-085 | SC-219-* ✅ |
| 220 | SLICE-220 | Core | FEFO checkout | RF-085 | SC-220-* ✅ |
| 221 | SLICE-221 | Docs | DEC-026 plataforma | — | SC-221-DOC ✅ |
| 222 | SLICE-222 | Ops | OpenAPI contrato 07 | DEC-037 | SC-222-* ✅ |
| 223 | SLICE-223 | Docs | Gate R10 piloto tienda | DEC-074 | SC-223-DOC ✅ |
| 224 | SLICE-224 | Ops | Kit despliegue Windows | DEC-026 | SC-224-OPS ✅ |
| 225 | SLICE-225 | Docs | Guía jornada piloto R8/R9 | RF-030, RF-098 | SC-225-DOC ✅ |
| 226 | SLICE-226 | Ops | Evidencia campo R10 | — | SC-226-PILOT ✅ |
| 227 | SLICE-227 | Ops | Ticket/HID piloto o N/A | RF-103, RF-105 | SC-227-* ✅ |
| 228 | SLICE-228 | Docs | Cierre gate R10 | DEC-074 | SC-228-DOC ✅ |
| 229 | SLICE-229 | Docs | Gate R11 caja/inventario | DEC-075 | SC-229-DOC ✅ |
| 230 | SLICE-230 | Core | Restaurar lotes FEFO al anular | RF-032, RF-085 | SC-230-* ✅ |
| 231 | SLICE-231 | Core/POS | Hold carrito (máx. N/turno) | RF-030 ext. | SC-231-* ✅ |
| 232 | SLICE-232 | Core/POS | Lista sugerencias reposición | RF-022 ext. | SC-232-* ✅ |
| 233 | SLICE-233 | Docs | Cierre gate R11 | DEC-075 | SC-233-DOC ✅ |
| 234 | SLICE-234 | Web | Companion foto preview+armed | RF-098 | SC-234-* ✅ |
| 235 | SLICE-235 | Core/POS | PLU corto + búsqueda Vender | RF-010/011 ext. | SC-235-* ✅ |
| 236 | SLICE-236 | Core/POS | Costo UI + margen supervisor | RF-061 | SC-236-* ✅ |
| 237 | SLICE-237 | Core/POS | Lista clientes factura en cobro | RF-097 ext. | SC-237-* ✅ |
| 238 | SLICE-238 | POS | Barcode en PDF etiquetas | RF-092 ext. | SC-238-* ✅ |
| 239 | SLICE-239 | Docs | Cierre gate R12 | DEC-077…080 | SC-239-DOC ✅ |
| 240 | SLICE-240 | Calidad | e2e `pos_app` verdes + OpenAPI margen | — | SC-240-* ✅ |
| 241 | SLICE-241 | Docs | Gate prep R3 fiscal/Kora (C-3) | DEC-081 | SC-241-DOC ✅ |
| 242 | SLICE-242 | Docs | Plan R3 + apertura gate fiscal | DEC-082 | SC-242-DOC ✅ |
| 243 | SLICE-243 | Core/POS | Cola DTE reintentos y UI supervisor | RF-051, DEC-083 | SC-243-* ✅ |
| 244 | SLICE-244 | Adapters | Gateway replay CI + doc SII_GATEWAY | RF-050, DEC-082 | SC-244-* ✅ |
| 245 | SLICE-245 | Ops | Runbook activación cert tienda | RF-003 | SC-245-OPS ✅ |
| 246 | SLICE-246 | Adapters | ComplementPort venta emitida (stub Kora) | DEC-084 | SC-246-* ✅ |
| 247 | SLICE-247 | Core/POS | RF-052 envío boleta | RF-052 | SC-247-* ✅ |
| 248 | SLICE-248 | Docs | Cierre gate R3 | DEC-082 | SC-248-DOC ✅ |
| 249 | SLICE-249 | Docs | Gate R13 piloto SII cert + DEC-086 | DEC-086 | SC-249-DOC ✅ |
| 250 | SLICE-250 | Ops | Índice unificado piloto cert | DEC-086 | SC-250-OPS ✅ |
| 251 | SLICE-251 | Ops | Plantilla evidencia R13 | RF-003 | SC-251-OPS ✅ |
| 252 | SLICE-252 | Docs | Guía jornada supervisor cert | RF-051, RF-052 | SC-252-DOC ✅ |
| 253 | SLICE-253 | Ops | Piloto campo cert (manual) | — | SC-253-PILOT ✅ |
| 254 | SLICE-254 | Docs | Cierre gate R13 | DEC-086 | SC-254-DOC ✅ |
| 255 | SLICE-255 | Docs | Gate prep R14 complementos | DEC-087 | SC-255-DOC ✅ |
| 256 | SLICE-256 | Docs | Plan R14 + apertura gate | DEC-088 | SC-256-DOC ✅ |
| 257 | SLICE-257 | Adapters | BoletaDelivery adaptador | DEC-088 | SC-257-* ✅ |
| 258 | SLICE-258 | Adapters | SaleEmitted HTTP stub | DEC-084 | SC-258-* ✅ |
| 259 | SLICE-259 | Ops | Runbook config complementos | — | SC-259-OPS ✅ |
| 260 | SLICE-260 | Docs | Cierre gate R14 | — | SC-260-DOC ✅ |
| 261 | SLICE-261 | Docs | Gate prep R15 SII producción | DEC-089 | SC-261-DOC ✅ |
| 262 | SLICE-262 | Docs | Plan R15 + apertura gate | DEC-090 | SC-262-DOC ✅ |
| 263 | SLICE-263 | Ops | Índice runbooks prod | DEC-090 | SC-263-OPS ✅ |
| 264 | SLICE-264 | Ops | Plantilla evidencia R15 | RF-003 | SC-264-OPS ✅ |
| 265 | SLICE-265 | Docs | Guía jornada supervisor prod | RF-051 | SC-265-DOC ✅ |
| 266 | SLICE-266 | Ops | Piloto campo prod (manual) | — | SC-266-PILOT ✅ |
| 267 | SLICE-267 | Docs | Cierre gate R15 | — | SC-267-DOC ✅ |
| 268 | SLICE-268 | Calidad | Higiene post-R15 + cobertura core | DEC-091 | SC-268-* ✅ |
| 269 | SLICE-269 | Calidad | Higiene companion_web legacy PWA | — | SC-269-* ✅ |
| 271 | SLICE-271 | Ops | Kit demo macOS `pos_app` | DEC-092 | SC-271-* ✅ |

Detalle R3: [`21-plan-revision-3.md`](21-plan-revision-3.md). Piloto cert R13: [`38-plan-piloto-sii-cert.md`](38-plan-piloto-sii-cert.md). Complementos R14: [`39-plan-complementos-r14.md`](39-plan-complementos-r14.md). SII prod R15: [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md). Detalle R9: [`29-plan-revision-higiene-catalogo.md`](29-plan-revision-higiene-catalogo.md). Piloto R10: [`32-plan-revision-piloto-r10.md`](32-plan-revision-piloto-r10.md). R11: [`34-esbozo-revision-r11.md`](34-esbozo-revision-r11.md). Detalle R8: [`28-plan-revision-operacion-tienda.md`](28-plan-revision-operacion-tienda.md). Detalle R7: [`27-plan-revision-catalogo-barrio.md`](27-plan-revision-catalogo-barrio.md). Detalle R6: [`25-plan-revision-operacion-comercial.md`](25-plan-revision-operacion-comercial.md). **Gates** 169, 176, 183, **190 (R7)**, **210 (R9)**; Olas R6 1–2 en código; **Ola 3** desde 184; código R7 desde 191; R8 Ola 1 cerrada.

## Orden TDD sugerido (semana orientativa)

| Semana | Slice | Entregable demo |
|--------|-------|-----------------|
| 1 | 0–1 | Crear/buscar producto por API/tests |
| 2 | 2–3 | Venta descuenta stock |
| 3 | 4–5 | Cierre caja + boleta fake |
| 4 | 6 | Tablet: venta real en UI |
| 5+ | 7–8 | Piloto certificación |

## Branching

- `main` estable.
- `feat/slice-N-descripcion` por vertical.
- No merge sin tests del slice en verde.

## Artefactos por slice

1. Actualizar `test/acceptance/*.md` si cambia comportamiento.
2. Changelog breve en `docs/CHANGELOG.md` (crear al SLICE-0).