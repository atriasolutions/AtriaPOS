# R14 — Activación complementos en tienda

**Slice:** SLICE-259 · **DEC:** DEC-088 · **RF:** RF-052 (adaptador).

Índice: [`r14-complementos-tienda-indice.md`](r14-complementos-tienda-indice.md).

**No incluir** en git: tokens Bearer, URLs con credenciales embebidas, capturas con PII.

## Cuándo usar

Tienda que quiere **registrar** envíos de boleta (JSONL) y/o **notificar** a un integrador (Kora, middleware) al emitir DTE, sin modificar el núcleo POS.

## Checklist (SC-259-OPS)

| # | Paso | OK |
|---|------|-----|
| 1 | Build con `ci-local` verde en el commit desplegado | ☐ |
| 2 | Backup ZIP SQLite (menú dueño / procedimiento R10) | ☐ |
| 3 | Definir modos en tabla abajo | ☐ |
| 4 | Arrancar POS con `dart-define` (ejemplo § comando) | ☐ |
| 5 | Venta de prueba → DTE **EMITIDA** (fake, replay o cert según fiscal) | ☐ |
| 6 | Diálogo post-cobro → **Enviar boleta** (si `BOLETA_DELIVERY` ≠ noop) | ☐ |
| 7 | Verificar: línea en `.jsonl` o POST recibido en integrador de prueba | ☐ |
| 8 | (Opcional) Reintento cola DTE emitida → segundo webhook si `SALE_EMITTED` http | ☐ |
| 9 | Rollback a `noop` para jornada demo sin integrador | ☐ |

## Configuración típica

### Piloto sin integrador (default)

Sin `dart-define` extra: ambos adaptadores `noop`. UI «Enviar boleta» sigue mostrando confirmación stub (núcleo DEC-085).

### Solo registro local de envíos boleta

| Variable | Valor ejemplo |
|----------|----------------|
| `BOLETA_DELIVERY` | `file` |
| `BOLETA_DELIVERY_FILE_PATH` | `C:\Atria\data\boleta_delivery.jsonl` |

Si omite `FILE_PATH` y hay DB en archivo, el POS usa `boleta_delivery.jsonl` en la misma carpeta.

### Solo webhook venta emitida

| Variable | Valor ejemplo |
|----------|----------------|
| `SALE_EMITTED_COMPLEMENT` | `http` |
| `SALE_EMITTED_HTTP_URL` | `https://integrador.ejemplo/hooks/sale-emitted` |
| `SALE_EMITTED_HTTP_TOKEN` | _(solo terminal)_ |

### Combinado (archivo + webhook)

Usar ambas tablas en un solo comando de arranque.

## Comando ejemplo Windows

Sustituir rutas y URLs; **no** pegar tokens en chat ni commits.

```powershell
flutter run -d windows `
  --dart-define=BOLETA_DELIVERY=file `
  --dart-define=BOLETA_DELIVERY_FILE_PATH=C:\Atria\data\boleta_delivery.jsonl `
  --dart-define=SALE_EMITTED_COMPLEMENT=http `
  --dart-define=SALE_EMITTED_HTTP_URL=https://integrador.ejemplo/hooks/sale-emitted `
  --dart-define=SALE_EMITTED_HTTP_TOKEN=<solo_en_terminal_local>
```

Release / kit Windows: mismo conjunto de defines en script local del operador (sin script con secretos en repo).

## Verificación rápida

| Comprobación | Esperado |
|--------------|----------|
| Cobro con EMITIDA | Venta OK aunque webhook falle (R-K4) |
| Enviar boleta → http 4xx | Snackbar error API; venta no revierte |
| `file` | Nueva línea JSON en archivo tras cada envío exitoso |
| Cerrar app y volver `noop` | Sin llamadas externas; archivo histórico persiste local |

## Rollback

1. Cerrar turno sin ventas a medias.
2. Reiniciar app **sin** defines `BOLETA_DELIVERY` / `SALE_EMITTED_COMPLEMENT` (o explícito `noop`).
3. Opcional: renombrar `.jsonl` de prueba fuera de la carpeta operativa.

## Fuera de alcance

- SMTP, WhatsApp Business API, SDK en núcleo.
- Sustitución de `DteGateway` por Kora.
- Guardar secretos en SQLite o export backup.