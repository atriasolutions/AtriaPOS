# Índice — emisión SII producción (R15)

**Programa:** [`docs/40-plan-sii-produccion.md`](../docs/40-plan-sii-produccion.md) · **Gate:** [`docs/40-gate-r15-sii-produccion.md`](../docs/40-gate-r15-sii-produccion.md) · **DEC-090**.

**Prerrequisitos:** Piloto cert R13 **CERRADO** ([`r13-piloto-sii-cert-indice.md`](r13-piloto-sii-cert-indice.md), evidencia local); R3 núcleo fiscal cerrado; Gate 0 vigente para **producción** (DEC distinto de jornada solo-cert).

**No commitear:** certificados, claves, CAF producción, capturas portal SII con PII, comandos con contraseñas.

## Orden recomendado (SC-263-OPS)

| # | Paso | Documento |
|---|------|-----------|
| 1 | Verificar certificación R13 cerrada | [`r13-piloto-sii-cert-indice.md`](r13-piloto-sii-cert-indice.md) |
| 2 | Autorización cliente producción | [`docs/gate0-slice8b-piloto.md`](../docs/gate0-slice8b-piloto.md) (anexo prod en evidencia R15, SLICE-266) |
| 3 | Repasar modos gateway | [`r3-dte-gateway-modos.md`](r3-dte-gateway-modos.md) |
| 4 | Backup SQLite antes de cambio ambiente | [`r10-jornada-piloto.md`](r10-jornada-piloto.md) § backup |
| 5 | Artefactos **producción** locales | CAF tipo 39 prod + `.pfx` vigente (fuera repo); ver [`sii-cert.md`](sii-cert.md) Fase B adaptada a prod |
| 6 | Checklist activación (detalle) | **SLICE-265** — `r15-jornada-supervisor-prod.md` (pendiente) |
| 7 | Registrar evidencia R15 | [`r15-piloto-campo-evidencia.md`](r15-piloto-campo-evidencia.md) |
| 8 | Complementos opcionales post-venta | [`r14-complementos-tienda-indice.md`](r14-complementos-tienda-indice.md) |

## Diferencia cert vs prod (DEC-090)

| Variable | Certificación (R13) | Producción (R15) |
|----------|---------------------|------------------|
| `SII_GATEWAY` | `live` | `live` |
| `SII_AMBIENTE` | `cert` | `prod` (solo terminal tienda) |
| CAF | Certificación | **Producción** (archivo distinto) |
| Portal validación | Ambiente cert | Ambiente producción |

Los `dart-define` con rutas y secretos se ejecutan **solo en consola local**; no pegar valores en git ni en issues.

## Relación con índices previos

| Índice | Uso |
|--------|-----|
| [`r13-piloto-sii-cert-indice.md`](r13-piloto-sii-cert-indice.md) | Obligatorio antes de prod |
| [`sii-piloto-indice.md`](sii-piloto-indice.md) | Atajo legacy; cert vía R13 |
| [`r3-activacion-cert-tienda.md`](r3-activacion-cert-tienda.md) | Paridad checklist; sustituir `cert` por `prod` solo con DEC-090 |
| [`r14-complementos-tienda-indice.md`](r14-complementos-tienda-indice.md) | Boleta/webhook opcional; no bloquea DTE |

## Criterio CERRADO R15 (resumen)

- Gate 0 producción + backup + `SII_GATEWAY=live` + `SII_AMBIENTE=prod` **solo** en caja autorizada.
- Primera venta **EMITIDA** con folio productivo (portal validado fuera del repo).
- Cola `PENDIENTE_DTE` probada o documentada (DEC-083).
- Rollback a `cert` o `fake` ejecutado y anotado en evidencia R15.
- Sin secretos en repositorio.

## Rollback rápido

1. Cierre turno o ventana sin ventas a medias.  
2. Backup si hubo ventas prod.  
3. Volver a `SII_AMBIENTE=cert` o `SII_GATEWAY=fake` según política tienda — ver [`r3-activacion-cert-tienda.md`](r3-activacion-cert-tienda.md) § Rollback y guía **SLICE-265**.