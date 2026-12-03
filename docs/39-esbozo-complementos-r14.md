# 39 — Esbozo revisión R14 · Complementos productivos

**Estado:** **prep autorizada** — DEC-087 (SLICE-255); plan [`39-plan-complementos-r14.md`](39-plan-complementos-r14.md); gate [`39-gate-r14.md`](39-gate-r14.md) desde SLICE-256.  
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

SLICE-256: plan + apertura gate 39.