# Jornada supervisor — piloto certificación SII (R13)

**Slice:** SLICE-252 · **Roles:** supervisor/dueño · **Ambiente:** certificación SII únicamente (DEC-086).

Índice: [`r13-piloto-sii-cert-indice.md`](r13-piloto-sii-cert-indice.md).

## Antes de abrir turno

1. Confirmar `scripts/ci-local.ps1` verde en el build desplegado.
2. **Opciones → Certificado SII:** estado **Válido** (`API-010`). Si no, no vender en `live` hasta corregir rutas/`dart-define` (ver [`sii-cert.md`](sii-cert.md)).
3. Backup ZIP de la base (menú dueño / procedimiento R10).

## Venta de prueba

1. Abrir turno con cajero o supervisor según política tienda.
2. Venta mínima → cobro → diálogo **Venta registrada**.
3. Verificar `dteStatus` **Emitida**, folio visible, **Copiar código** de venta para evidencia local.
4. (Opcional SLICE-247) Si emitida, probar **Enviar boleta** con correo de prueba → mensaje stub (sin SMTP real).

## Cola DTE (RF-051, SLICE-243)

1. **Opciones → Cola DTE** (supervisor): revisar pendientes y tipo documento (39/61).
2. Simular fallo (red cortada o timeout según runbook): venta debe quedar `Pendiente de envío al SII` sin bloquear caja.
3. Reconectar o **reanudar app**: auto-retry DEC-083 (debounce ~2 min) o reintento manual desde cola.
4. Anotar en evidencia si hubo pendientes y cómo se resolvieron (sin pegar XML).

## Factura / NC (smoke opcional)

Solo si la tienda lo requiere en cert: una factura o NC según guías existentes (`sii-cert.md`). Fuera del mínimo R13.

## Cierre jornada cert

1. Sin ventas a medias; cerrar turno.
2. Export backup post-jornada.
3. **Rollback** a `SII_GATEWAY=fake` si la caja vuelve a demos (obligatorio documentar en evidencia R13).
4. Completar [`r13-piloto-campo-evidencia.md`](r13-piloto-campo-evidencia.md).

## Fuera de esta guía

- SII producción, Kora emisor, Transbank live.
- Adjuntar capturas o RUT en el repositorio.