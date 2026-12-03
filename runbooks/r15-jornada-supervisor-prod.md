# Jornada supervisor — emisión SII producción (R15)

**Slice:** SLICE-265 · **Roles:** supervisor/dueño · **Ambiente:** producción SII (DEC-090).

**Prerrequisitos:** R13 cert **CERRADO** · Gate 0 producción (local) · Índice [`r15-sii-produccion-indice.md`](r15-sii-produccion-indice.md).

## Antes de abrir turno

1. Confirmar evidencia R13 cerrada y Gate 0 producción vigente (fuera del repo).
2. Confirmar `ci-local` verde en el build desplegado (CI **no** usa prod).
3. **Opciones → Certificado SII:** estado **Válido** con certificado y CAF **producción** cargados (rutas `dart-define` solo en terminal caja).
4. Backup ZIP de la base **antes** del primer folio productivo (procedimiento R10).
5. Revisar folios disponibles en CAF prod; no usar CAF de certificación.

## Activación (referencia)

Variables en consola local: `SII_GATEWAY=live` y `SII_AMBIENTE=prod`. **No** commitear comandos con contraseñas — ver [`r3-dte-gateway-modos.md`](r3-dte-gateway-modos.md) y Fase B en [`sii-cert.md`](sii-cert.md) adaptada a prod.

## Venta de prueba productiva

1. Abrir turno; comunicar a caja que la jornada es **folio real**.
2. Venta mínima → cobro → diálogo **Venta registrada**.
3. Verificar `dteStatus` **Emitida**, folio productivo, **Copiar código** de venta → bitácora local (no git).
4. Validar folio en portal SII **producción** (captura fuera del repo).
5. (Opcional R14) **Enviar boleta** vía adaptador configurado (`noop` | `file` | `http`) — [`r14-activacion-complementos-tienda.md`](r14-activacion-complementos-tienda.md).

## Cola DTE (RF-051, DEC-083)

1. **Opciones → Cola DTE:** revisar pendientes; folios productivos no deben quedar sin supervisión prolongada.
2. Ante timeout/red: estado `Pendiente de envío al SII`; la caja sigue operativa.
3. Reanudar app o reintento manual; documentar resolución en [`r15-piloto-campo-evidencia.md`](r15-piloto-campo-evidencia.md).
4. No adjuntar XML ni respuestas SII con datos sensibles al repositorio.

## Operación post-primera venta

- Monitorear consumo de folios CAF prod.
- Anulaciones/NC del día: seguir política tienda y RF existentes; anotar en evidencia local si aplica.
- Si se activan complementos HTTP, verificar que fallos no revierten venta (DEC-088).

## Cierre jornada prod (o rollback)

1. Sin ventas a medias; cerrar turno.
2. Export backup post-jornada (contiene ventas con folios reales — custodia local).
3. **Rollback** a `SII_AMBIENTE=cert` o `SII_GATEWAY=fake` si la caja vuelve a pruebas o demos — documentar en evidencia R15.
4. Completar checklist en [`r15-piloto-campo-evidencia.md`](r15-piloto-campo-evidencia.md).

## Fuera de esta guía

- Cambiar contratos API o código núcleo sin gate R15.
- Kora emisor obligatorio, Transbank live, fiado.
- SMTP/WhatsApp nativo en app (solo adaptadores R14).
- Publicar folios, RUT o capturas en el repositorio.