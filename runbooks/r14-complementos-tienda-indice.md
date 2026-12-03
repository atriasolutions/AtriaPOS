# Índice — complementos R14 en tienda

**Programa:** [`docs/39-plan-complementos-r14.md`](../docs/39-plan-complementos-r14.md) · **DEC-088**.

Complementos **opcionales**: el POS vende igual con todo en `noop` (default CI y piloto).

## Documentos

| Tema | Archivo |
|------|---------|
| Activación checklist tienda | [`r14-activacion-complementos-tienda.md`](r14-activacion-complementos-tienda.md) |
| Envío boleta RF-052 | [`r14-boleta-delivery-modos.md`](r14-boleta-delivery-modos.md) |
| Webhook venta emitida | [`r14-sale-emitted-webhook.md`](r14-sale-emitted-webhook.md) |
| Fiscal / cert (independiente) | [`r13-piloto-sii-cert-indice.md`](r13-piloto-sii-cert-indice.md) |

## Matriz `dart-define` (resumen)

| Variable | Valores | Default |
|----------|---------|---------|
| `BOLETA_DELIVERY` | `noop` \| `file` \| `http` | `noop` |
| `SALE_EMITTED_COMPLEMENT` | `noop` \| `http` | `noop` |

Detalle de rutas, URLs y tokens: guía de activación. **Nunca** commitear valores reales.

## Orden recomendado (SC-259-OPS)

1. `scripts/ci-local.ps1` verde en build a desplegar.
2. Decidir modos (piloto: ambos `noop`).
3. Si `file`: carpeta datos fuera del repo, backup SQLite.
4. Si `http`: webhook de prueba + token solo en terminal local.
5. Venta emitida → opcional envío boleta UI → verificar archivo o receptor HTTP.
6. Rollback a `noop` documentado antes de demos sin integrador.

## Relación con DTE

`SII_GATEWAY` y complementos R14 son **independientes**: se puede tener DTE `fake` con boleta `file` para ensayo, o DTE `live` en cert con complementos `noop`.