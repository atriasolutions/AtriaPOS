# 39 — Esbozo revisión R14 · Complementos productivos

**Estado:** **plan autorizado** — DEC-088 (SLICE-256); implementación 257–260; gate [`39-gate-r14.md`](39-gate-r14.md) **abierto**.  
**Prerrequisito:** R3 ✅; R13 ✅; stubs DEC-084/085 en núcleo.

## Objetivo

Ofrecer adaptadores **opcionales** para envío de boleta post-venta y evento venta emitida hacia complementos (Kora u otros), manteniendo el POS autónomo.

## Fuera del esbozo

- Emisión DTE por Kora en lugar del POS.
- SII ambiente producción.
- CRM, ERP, marketing omnicanal obligatorio.

## Temas candidatos

| Área | Notas |
|------|--------|
| BoletaDelivery real | Config tienda; secreto fuera repo |
| SaleEmitted HTTP | Webhook opcional; timeout no bloquea |
| Observabilidad | Log estructurado sin PII en repo |

## Próximo paso

Implementar **SLICE-257** (`BoletaDelivery` adaptador) según DEC-088.