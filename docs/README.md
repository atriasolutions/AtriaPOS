# Documentación — Atria POS (segmento D, almacén de barrio)

Índice de definición previa al desarrollo.

**Gates:** [Gate 1](12-cierre-gate-1.md) ✅ → [Plan definición](15-plan-definicion-pre-implementacion.md) → [Gate 2](17-cierre-gate-2.md) antes de SLICE-1 TDD → **revisión 2** ✅ (SLICE-59…77, acta [19](19-revision-progreso-20251120.md) §12) → **revisión intermedia UX** ([20c](20c-plan-revision-intermedia-operacion.md), SLICE-78…83) → **Bloque A** ✅ (SLICE-85…94, acta §14) → **Bloque B** [22](22-plan-companion-web.md) (planificación habilitada) → **R5** [24](24-plan-revision-multi-rubro.md) (SLICE-161–167) → **R6** [25](25-plan-revision-operacion-comercial.md) (Gate 169 ✅; Ola 1 170–175 ✅; Gate Ola 2 [176](25-ola-2-backoffice.md) ✅; código Ola 2 desde 177) → **R7** [27](27-plan-revision-catalogo-barrio.md) (Gate 190 ✅; código 191–197) → **R8** [28](28-plan-revision-operacion-tienda.md) (Ola 1 ✅) → **R9** [29](29-plan-revision-higiene-catalogo.md) ✅ → **R10 piloto tienda** [32](32-plan-revision-piloto-r10.md) ✅ → backlog núcleo [33](33-backlog-marco-nucleo.md) · **R11** [34](34-esbozo-revision-r11.md) ✅ (229–233) · **R12** [35](35-esbozo-revision-r12.md) ✅ (235–239) → A-2 SLICE-240 ✅ → **R3** [21-plan-revision-3.md](21-plan-revision-3.md) (242 ✅; gate [37](37-gate-r3.md); prep [36](36-gate-r3-prep.md) cerrado).

| # | Documento | Propósito |
|---|-----------|-----------|
| 00 | [Contexto y alcance](00-contexto-y-alcance.md) | Problema, usuarios, límites del producto |
| 01 | [Perfil segmento D](01-perfil-segmento-d.md) | Benchmark y propuesta de valor |
| 02 | [Visión y principios](02-vision-y-principios.md) | Norte del producto y decisiones de diseño |
| 03 | [Dominio y glosario](03-dominio-y-glosario.md) | Ubiquitous language |
| 04 | [Requisitos funcionales](04-requisitos-funcionales.md) | RF numerados + criterios de aceptación |
| 05 | [Requisitos no funcionales](05-requisitos-no-funcionales.md) | RNF, seguridad, SII, offline |
| 06 | [Arquitectura](06-arquitectura.md) | Capas, bounded contexts, stack propuesto |
| 07 | [Contratos API pública](07-contratos-api-publica.md) | Superficie bajo prueba (TDD) |
| 08 | [Modelo de datos conceptual](08-modelo-datos-conceptual.md) | Entidades y relaciones |
| 09 | [Estrategia TDD](09-estrategia-tdd.md) | Vertical slices, pruebas de comportamiento |
| 10 | [Plan de entregas](10-plan-entregas.md) | Orden de slices y definición de hecho |
| 11 | [Riesgos y supuestos](11-riesgos-y-supuestos.md) | Etiquetas OBSERVADO / INFERIDO / ESPECULATIVO |
| 12 | [Cierre Gate 1](12-cierre-gate-1.md) | Checklist de confirmación antes de codear |
| 13 | [Mapeo documentación](13-mapeo-documentacion.md) | Inventario, dependencias, RF↔API↔slice |
| 14 | [Núcleo y complementos Kora](14-nucleo-y-complementos-kora.md) | POS autónomo; Kora opcional |
| 15 | [Plan definición pre-impl.](15-plan-definicion-pre-implementacion.md) | Fases 0–7, workshops, Gate 2 |
| 16 | [Registro decisiones DEC](16-registro-decisiones.md) | 40 decisiones P0–P3 |
| 17 | [Cierre Gate 2](17-cierre-gate-2.md) | Autorización SLICE-1+ |
| 18 | [Diagnóstico pruebas](18-diagnostico-pruebas.md) | Baseline suites, cobertura core, foco pre-slice |
| 19 | [Revisión progreso post-tag 2026-11-20](19-revision-progreso-20251120.md) | Acta vigente — R2 cerrada SLICE-77; SLICE-50 BLE ABIERTO |
| 19 (hist.) | [Revisión progreso 2025-11-19](19-revision-progreso-20251119.md) | Acta MVP merge PR #1/#2 (histórica) |
| 20 | [Plan revisión 2 Atria POS](20-plan-revision-2-atria-pos.md) | R2 cerrada — SLICE-59…76 producto; SLICE-77 cierre |
| 20c | [Revisión intermedia piloto UX](20c-plan-revision-intermedia-operacion.md) | Post-R2, pre-R3 |
| 20b | [Esbozo revisión 3 SII/Kora](20b-esbozo-revision-3.md) | Fuera de alcance R2 |
| 21 | [Bloque A — operación y productos](21-plan-revision-operacion-productos.md) | Cerrado SLICE-94; scanner-first, NC/factura |
| 23 | [Gate R4-A respuestas](23-gate-r4-a-respuestas.md) | Decisiones Bloque A |
| 22 | [Bloque B — companion web](22-plan-companion-web.md) | Stub; planificación slices habilitada post-SLICE-94 |
| 24 | [Revisión multi-rubro R5](24-plan-revision-multi-rubro.md) | Perfil operativo por tienda |
| 25 | [Operación comercial R6](25-plan-revision-operacion-comercial.md) | 3 olas: [Ola 1 caja](25-ola-1-caja-cobro.md), [Ola 2 backoffice](25-ola-2-backoffice.md), [Ola 3 integraciones](25-ola-3-integraciones.md) |
| 26 | [Discovery negocio de barrio](26-discovery-negocio-barrio.md) | Matrices catálogo/inventario/config; backlog P0–P2; feedback externo |
| 27 | [Catálogo barrio R7](27-plan-revision-catalogo-barrio.md) | Slices 190–197; preset `negocio_barrio`; DEC-073 |
| 28 | [Operación tienda R8](28-plan-revision-operacion-tienda.md) | Ola 1 ticket/backup/HID ✅; piloto hardware aplazado |
| 29 | [Higiene y catálogo R9](29-plan-revision-higiene-catalogo.md) | Slices 210–222; sin SII ni piloto periféricos |
| 30 | [Gate catálogo P2](30-gate-catalogo-p2.md) | Gate B: foto, peso ficha, lote/FEFO (216–220) |
| 31 | [Gate plataforma R9](31-gate-plataforma-r9.md) | Gate C: Windows canónico, companion Android (221) |
| 32 | [Piloto tienda R10](32-plan-revision-piloto-r10.md) | Gate piloto operación Windows + companion (223–228) |
| 33 | [Backlog marco núcleo](33-backlog-marco-nucleo.md) | Qué se puede incluir sin salir de docs 00/04 (post-R10) |
| 34 | [R11 caja/inventario](34-esbozo-revision-r11.md) | Gate cerrado: hold / void-lote / reposición (229–233) |
| 35 | [R12 catálogo/operación](35-esbozo-revision-r12.md) | Gate cerrado: PLU, margen, clientes factura, barcode PDF (235–239) |
| — | [Plan fiscal R3](21-plan-revision-3.md) | Slices 242–248 ✅ cerrado; **no** es el doc 21 Bloque A |
| 36 | [Gate prep R3](36-gate-r3-prep.md) | Prep cerrado (241–242) |
| 37 | [Gate R3 fiscal](37-gate-r3.md) | Programa emisión núcleo — **cerrado** |
| 38 | [Piloto SII cert R13](38-plan-piloto-sii-cert.md) | Gate piloto certificación — **cerrado** |
| 39 | [Complementos R14](39-plan-complementos-r14.md) | Gate complementos — **cerrado** |
| 40 | [SII producción R15](40-plan-sii-produccion.md) | Gate **cerrado** (261–267) |
| 08b | [Esquema SQLite v1](08b-esquema-sqlite-v1.md) | Histórico; esquema vigente en Drift / `packages/core` |
| — | [ADRs](decisiones/README.md) | Plantilla decisiones |

## Convención de edición

- Idioma: español Chile.
- Criterios de aceptación: formato **Dado / Cuando / Entonces**.
- IDs estables: `RF-xxx`, `RNF-xxx`, `API-xxx`, `SLICE-xxx`.