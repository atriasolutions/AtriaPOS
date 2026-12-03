# R14 — Modos envío boleta (`BOLETA_DELIVERY`)

**Slice:** SLICE-257 · **DEC:** DEC-088 · **RF:** RF-052 (adaptador).

Índice tienda: [`r14-complementos-tienda-indice.md`](r14-complementos-tienda-indice.md) · Activación: [`r14-activacion-complementos-tienda.md`](r14-activacion-complementos-tienda.md).

Núcleo conserva `SendSaleBoleta`; esta guía solo configura el adaptador en `packages/adapters`.

## Modos

| `BOLETA_DELIVERY` | Comportamiento |
|-------------------|----------------|
| `noop` (default) | Sin efecto (piloto, CI) |
| `file` | Append JSONL a ruta local |
| `http` | POST JSON a webhook |

## Variables (nunca en git)

| Variable | Modo | Uso |
|----------|------|-----|
| `BOLETA_DELIVERY_FILE_PATH` | `file` | Ruta absoluta `.jsonl` (si vacío, POS usa `boleta_delivery.jsonl` junto a la DB) |
| `BOLETA_DELIVERY_HTTP_URL` | `http` | URL webhook |
| `BOLETA_DELIVERY_HTTP_TOKEN` | `http` opcional | Bearer token local |

## Ejemplo Windows

```powershell
flutter run -d windows `
  --dart-define=BOLETA_DELIVERY=file `
  --dart-define=BOLETA_DELIVERY_FILE_PATH=C:\Atria\data\boleta_delivery.jsonl
```

Webhook:

```powershell
  --dart-define=BOLETA_DELIVERY=http `
  --dart-define=BOLETA_DELIVERY_HTTP_URL=https://integrador.ejemplo/cl/boleta
```

## Referencias

- Factory: `packages/adapters/lib/boleta_delivery_factory.dart`
- Contrato API: doc 07 `boleta-delivery`