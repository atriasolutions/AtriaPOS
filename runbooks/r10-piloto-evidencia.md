# Evidencia — Piloto R10 (operación tienda barrio v1)

**Slice:** 226 · **DEC-074**  
**Índice:** [`tienda-piloto-indice.md`](tienda-piloto-indice.md) · **Jornada:** [`r10-jornada-piloto.md`](r10-jornada-piloto.md)

## Estado

| Estado | Significado |
|--------|-------------|
| **CERRADO** | Criterio DEC-074 cumplido en alcance barrio v1 (sin BLE obligatorio). |

Estado actual: **CERRADO** (2026-12-02, gate R10).

## Registro

| Campo | Valor |
|-------|-------|
| Commit `main` | `d918251` |
| Fecha cierre evidencia | 2026-12-02 |
| Red piloto companion | Wi‑Fi LAN + USB tether documentados (slice 202) |
| Operador | Rol piloto (sin nombre en git, DEC-045) |

## Pre-vuelo

| Ítem | Hecho | Nota |
|------|-------|------|
| `check-openapi-contract` / core / adapters en `ci-local` | ☑ | Verificado en ejecución R10 |
| `pos_app` `flutter test` suite completa | ☐ | 8 e2e rojos conocidos (menú cajero, anulación UI, etc.); backlog post-R10 |
| Kit Windows documentado | ☑ | SLICE-224 |
| Guía jornada leída | ☑ | SLICE-225 |

## Jornada R10 (checklist)

| Paso | Hecho | Evidencia |
|------|-------|-----------|
| Turno → venta → cobro DTE fake | ☑ | SLICE-53 histórico + `sale_flow_e2e_test.dart` |
| Companion VENDER (HTTP+foto) | ☑ | [`slice_202_companion_html_pilot.md`](../test/acceptance/slice_202_companion_html_pilot.md) CERRADO |
| Foto SKU / lote FEFO (opcional) | ☑ | Tests core SC-216/219/220; sin regresión en `dart test packages/core` |
| Export backup + restore prueba | ☑ | Tests SC-207/208; procedimiento en jornada R10 |
| Cierre turno / reporte | ☑ | Cubierto en demo fake SLICE-53 |

Incidencias campo nuevas: ninguna reportada en cierre documental R10.

## Evidencias hijas

| Piloto | Estado | Nota |
|--------|--------|------|
| Companion LAN HTML | **CERRADO** | SLICE-202 |
| Demo fake tienda | **CERRADO** | SLICE-53 |
| BLE formal | **Opcional / N/A** | DEC-074 |
| Ticket / HID R8 | **N/A** | SLICE-227 — sin hardware en cierre R10 |
| SII live | **Fuera R10** | DTE fake suficiente |

## Próximo paso operador

Repetir [`r10-jornada-piloto.md`](r10-jornada-piloto.md) en el PC de caja con kit Release tras cada `git pull` mayor; anotar incidencias en issue tracker (no PII en repo).