# 25 — Revisión R6 · Operación comercial (3 olas)

**Estado:** Ola 1 y Ola 2 entregadas en `main` (170–175, 177–182); Gate Ola 3 (SLICE-183) cerrado en documentación; código Ola 3 desde SLICE-184  
**Prerrequisito:** R5 multi-rubro entregado ([`24-plan-revision-multi-rubro.md`](24-plan-revision-multi-rubro.md), SLICE-161–167); UX shell SLICE-168 en `main`.  
**No sustituye:** revisión 3 SII/Kora ([`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md)).

## Objetivo

Cerrar la brecha con un POS estándar en **cobro mixto**, **movimientos de caja**, **resumen y cierre con desglose**, y en olas siguientes **promos básicas**, **export contable** y **terminal Transbank** + **presets por rubro** — sin piloto SII, sin fiado ni omnicanal.

## Límites acordados

| Incluye | Excluye |
|---------|---------|
| Pago combinado boleta y factura (receptor 8 campos; `DteGateway` existente) | Integración SII live, Kora emisión centralizada |
| RF-042 retiros/ingresos en turno; RF-041 con totales por medio | RF-034 fiado ([DEC-068](decisiones/DEC-068-fiado-fuera-r5.md)) |
| Resumen post-venta en pantalla (sin impresora térmica en Ola 1) | CRM, loyalty, e-commerce |
| Ola 2: RF-033 promos v1, RF-062 CSV, RF-022 alertas | Cupones omnicanal, ERP |
| Ola 3: `PaymentTerminalGateway`, presets doc 24 §fase 2 | Mercado Pago, multi-cadena |

## Planes por ola

| Documento | Slices | Contenido |
|-----------|--------|-----------|
| [`25-ola-1-caja-cobro.md`](25-ola-1-caja-cobro.md) | 169–175 | Gate R6, combinado, RF-042, cierre medios |
| [`25-ola-2-backoffice.md`](25-ola-2-backoffice.md) | 176–182 | Promos, export, alertas stock |
| [`25-ola-3-integraciones.md`](25-ola-3-integraciones.md) | 183–188 | Transbank, presets rubro |

## Gate R6 (SLICE-169)

Checklist: [`test/acceptance/slice_169_gate_r6.md`](../test/acceptance/slice_169_gate_r6.md).

Decisiones cerradas en gate:

- Pago combinado: [DEC-069](decisiones/DEC-069-pago-combinado-r6.md).
- Retiros/ingresos: [DEC-070](decisiones/DEC-070-retiros-caja-r6.md).
- Promos Ola 2 (acota DEC-068): [DEC-071](decisiones/DEC-071-promos-r6.md).
- Transbank Ola 3 (criterios): [DEC-072](decisiones/DEC-072-transbank-r6.md).

**DoD Gate:** acceptance SC-169-* ✅; filas 169+ en [`10-plan-entregas.md`](10-plan-entregas.md); DEC en [`16-registro-decisiones.md`](16-registro-decisiones.md).

## Estado técnico de partida

| Área | Estado |
|------|--------|
| Core `ConfirmCheckoutInput.payments` (lista) | ✅ validación suma y `changeClp` |
| `shiftExpectedCashClp` con varios pagos efectivo | ✅ |
| API `CheckoutRequest.payments` | ✅ lista; UI envía un solo ítem |
| RF-042 dominio/persistencia | ✅ SLICE-172 |
| Cierre caja desglose por medio | ✅ SLICE-174/175 |
| UI combinado y movimientos caja | ✅ SLICE-171/173 |
| RF-033, RF-062, RF-022 (alertas) | ✅ Ola 2 (177–182) |

## Orden de slices (resumen)

| # | Slice | Ola | Resumen | RF |
|---|-------|-----|---------|-----|
| 168 | SLICE-168 | — | Opciones / shell cobro (entregado) | — |
| 169 | SLICE-169 | 1 | Gate R6 | — |
| 170 | SLICE-170 | 1 | Tests pago combinado core | RF-031 |
| 171 | SLICE-171 | 1 | UI cobro combinado | RF-031 |
| 172 | SLICE-172 | 1 | Movimientos caja core | RF-042 |
| 173 | SLICE-173 | 1 | UI retiros/ingresos | RF-042 |
| 174 | SLICE-174 | 1 | Cierre: efectivo + medios | RF-041 |
| 175 | SLICE-175 | 1 | UI cierre + resumen venta | RF-041 |
| 176 | SLICE-176 | 2 | Gate Ola 2 promos | — |
| 177 | SLICE-177 | 2 | Motor promo core | RF-033 |
| 178 | SLICE-178 | 2 | UI promos | RF-033 |
| 179 | SLICE-179 | 2 | Export CSV core | RF-062 |
| 180 | SLICE-180 | 2 | UI export | RF-062 |
| 181 | SLICE-181 | 2 | Alertas stock core | RF-022 |
| 182 | SLICE-182 | 2 | UI alertas | RF-022 |
| 183 | SLICE-183 | 3 | Gate Transbank + preset | — |
| 184 | SLICE-184 | 3 | Puerto terminal | RF-099 |
| 185 | SLICE-185 | 3 | Adapter sandbox | RF-099 |
| 186 | SLICE-186 | 3 | UI cobro terminal | RF-099 |
| 187 | SLICE-187 | 3 | Presets rubro | RF-099 |
| 188 | SLICE-188 | 3 | UI aplicar preset | RF-099 |

Detalle TDD, acceptance y dependencias: documentos por ola enlazados arriba.

## Dependencias entre olas

```mermaid
flowchart TB
  R5[R5 SLICE-167]
  G169[169 Gate R6]
  O1[Ola 1 slices 170-175]
  G176[176 Gate Ola 2]
  O2[Ola 2 slices 177-182]
  G183[183 Gate Ola 3]
  O3[Ola 3 slices 184-188]
  R5 --> G169 --> O1
  O1 --> G176 --> O2
  O1 --> G183
  G183 --> O3
```

Ola 2 recomienda esperar SLICE-174 si el CSV debe listar medios de pago por venta.

## Riesgos

| Riesgo | Mitigación |
|--------|------------|
| UI combinado en táctil | Flujo paso a paso (Ola 1 plan) |
| Efectivo esperado con retiros | Fórmula en DEC-070 + tests golden |
| Promos y total DTE | Emisión sobre total post-descuento |
| Transbank sin hardware | Sandbox + [`runbooks/transbank-piloto-sandbox.md`](../runbooks/transbank-piloto-sandbox.md) |

## Artefactos por slice

1. `test/acceptance/slice_NN_*.md`  
2. Actualizar [`04-requisitos-funcionales.md`](04-requisitos-funcionales.md) y [`07-contratos-api-publica.md`](07-contratos-api-publica.md) cuando cambie contrato.  
3. [`12b-matriz-verificacion-automatizacion.md`](12b-matriz-verificacion-automatizacion.md) por escenario SC.  
4. [`CHANGELOG.md`](CHANGELOG.md) al cierre; commit `feat(slice-N): …`.

## Confirmación

Revisión **R6 planificada** 2026-11-30. **No abrir código Ola 1** hasta cerrar SLICE-169 en la misma sesión de implementación o acta explícita del operador.