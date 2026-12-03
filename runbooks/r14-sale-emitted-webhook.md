# R14 — Webhook venta emitida (`SALE_EMITTED_COMPLEMENT`)

**Slice:** SLICE-258 · **DEC:** DEC-084 / DEC-088.

Índice tienda: [`r14-complementos-tienda-indice.md`](r14-complementos-tienda-indice.md) · Activación: [`r14-activacion-complementos-tienda.md`](r14-activacion-complementos-tienda.md).

Evento disparado tras DTE **EMITIDA** (checkout o reintento cola). Fallo del webhook **no** anula la venta (R-K4).

## Modos

| `SALE_EMITTED_COMPLEMENT` | Comportamiento |
|---------------------------|----------------|
| `noop` (default) | Sin llamada externa |
| `http` | POST JSON a URL configurada |

## Variables (nunca en git)

| Variable | Uso |
|----------|-----|
| `SALE_EMITTED_HTTP_URL` | URL webhook (requerida en modo `http`) |
| `SALE_EMITTED_HTTP_TOKEN` | Bearer opcional |

## Payload JSON (referencia)

```json
{
  "storeId": "t1",
  "saleId": "sale_01",
  "totalClp": 1500,
  "documentType": 39,
  "folio": 42,
  "emittedAt": "2026-01-01T12:00:00.000Z"
}
```

## Ejemplo Windows

```powershell
flutter run -d windows `
  --dart-define=SALE_EMITTED_COMPLEMENT=http `
  --dart-define=SALE_EMITTED_HTTP_URL=https://kora.ejemplo/api/pos/sale-emitted
```

Combinar con [`r14-boleta-delivery-modos.md`](r14-boleta-delivery-modos.md) si se usan ambos complementos.

## Referencias

- Factory: `packages/adapters/lib/sale_emitted_complement_factory.dart`
- Puerto: `SaleEmittedComplementPort` en `packages/core`