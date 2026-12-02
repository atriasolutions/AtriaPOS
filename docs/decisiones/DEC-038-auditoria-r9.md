# DEC-038 — Auditoría campos mínimos (cierre gate R9)

**Estado:** ✅ Decidido — **sin slice 214** (2026-12-02)  
**Prioridad:** P1  
**Slices:** 210 (gate); ~~214~~ N/A

## Pregunta

¿Falta código respecto a RF-070/086 (quién, cuándo, qué, sin PII innecesaria)?

## Checklist vs implementación (`GetAuditTrail`)

| Requisito RF-070/086 | Implementación actual | ¿Cubre? |
|----------------------|------------------------|---------|
| Quién confirmó venta | `actorUserId` en CONFIRMA_VENTA | ✅ |
| Quién anuló | `voidedByUserId` → ANULA_VENTA | ✅ |
| Quién ajustó stock | `mov.actorId` en AJUSTE_STOCK | ✅ |
| Timestamp evento | `occurredAt` | ✅ |
| Resumen legible | `summary` | ✅ |
| Referencia entidad | `refId` | ✅ |
| Alta usuario POS | CREA_USUARIO con actor | ✅ |
| Config tienda | CONFIG_TIENDA vía eventos | ✅ |
| Pagos Transbank | Categoría PAGOS **stub** vacío | 🔶 Documentado en RF-086 |
| Export auditoría | No (RF-086 sin export) | ✅ Fuera alcance MVP |

## Decisión

**DEC-038 cerrado en gate 210:** RF-070/086 ya implementados en núcleo. El hueco **PAGOS** es stub intencional hasta integración terminal; no abre SLICE-214.

## Seguimiento opcional (fuera R9)

- Eventos PAGOS cuando Transbank live (programa parqueado).