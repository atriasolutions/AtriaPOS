# 39 — Gate complementos productivos (R14)

**Estado:** **Abierto** (256 ✅ doc; 257–260 pendientes).  
**Prerrequisito:** Prep R14 cerrado — [`39-gate-r14-prep.md`](39-gate-r14-prep.md), SLICE-255 ✅.  
**Plan madre:** [`39-plan-complementos-r14.md`](39-plan-complementos-r14.md).

## Objetivo

Cerrar adaptadores opcionales post-venta (`BoletaDelivery`, `SaleEmittedComplement`) sin acoplar Kora al checkout ni al `DteGateway`.

## Alcance in

| Tema | Slice |
|------|-------|
| DEC-088 + plan + filas doc 10 | 256 ✅ |
| BoletaDelivery adaptador file/http | 257 ✅ |
| SaleEmitted HTTP complement | 258 ✅ |
| Runbook config complementos tienda | 259 ✅ |
| Cierre documental | 260 |

## Fuera de alcance

- Sustituir `DteGateway` por Kora emisor.
- SII producción, Transbank live, fiado, ERP, omnicanal.
- API keys, tokens o URLs con secretos en repositorio u OpenAPI.
- SMTP/WhatsApp SDK embebido en núcleo.

## DoD gate (SC-260-DOC)

- [x] DEC-088 en doc 16 (SLICE-256).
- [x] SLICE-257: BoletaDelivery file/http + factory; núcleo default noop.
- [x] SLICE-258: SaleEmitted HTTP; fallo no bloquea venta.
- [x] SLICE-259: runbook `BOLETA_DELIVERY` / webhook sin secretos en git.
- [ ] Filas 255–260 ✅ en doc 10.
- [ ] Acceptance `slice_260_cierre_gate_r14.md`.

## Prerrequisitos desarrollo

1. `dart test packages/core` verde con adaptadores en noop.
2. Leer doc 14 y DEC-084/085 antes de cablear `PosComposition`.

## Referencias

- DEC-088: [`decisiones/DEC-088-r14-complementos-frontera.md`](decisiones/DEC-088-r14-complementos-frontera.md)
- Acceptance apertura: `test/acceptance/slice_256_gate_r14.md`
- Prep: DEC-087, SLICE-255