# Evidencia — Piloto R15 producción SII

**Slice:** 266 (cierre campo) · **DEC-090** · **Plantilla:** SLICE-264  
**Índice:** [`r15-sii-produccion-indice.md`](r15-sii-produccion-indice.md) · **Jornada:** [`r15-jornada-supervisor-prod.md`](r15-jornada-supervisor-prod.md)

## Estado

| Estado | Significado |
|--------|-------------|
| PREPARADO | Plantilla lista; piloto prod no registrado en repo |
| CERRADO | Checklist R15 cumplido; rollback documentado (SLICE-266) |

Estado actual: **PREPARADO**

## Registro (sin PII en repo)

| Campo | Valor |
|-------|-------|
| Commit referencia | _(completar operador al CERRADO SLICE-266)_ |
| Fecha cierre | _(local)_ |
| Ciclo | R15 post R13 cert **CERRADO** |
| Operador | Rol piloto (DEC-045; sin nombre en git) |
| Gate 0 producción | ☐ Archivo local / acta fuera repo |

## Pre-vuelo

| Ítem | Hecho |
|------|-------|
| Evidencia R13 **CERRADO** ([`r13-piloto-campo-evidencia.md`](r13-piloto-campo-evidencia.md)) | ☐ |
| Gate 0 producción firmado (fuera repo) | ☐ |
| Índice R15 leído | ☐ |
| Backup pre-`prod` documentado | ☐ |
| `ci-local` verde en commit desplegado | ☐ |
| CAF **producción** + `.pfx` en carpeta local segura | ☐ |

## Checklist campo (SC-266-PILOT)

| Paso | Hecho | Nota |
|------|-------|------|
| `SII_GATEWAY=live` + `SII_AMBIENTE=prod` solo en terminal tienda | ☐ | Sin valores en git; ver [`r3-dte-gateway-modos.md`](r3-dte-gateway-modos.md) |
| Certificado **Válido** en app (mismo emisor prod) | ☐ | UI cert SLICE-21 |
| CAF producción cargado (`SII_CAF_PATH` local) | ☐ | Archivo distinto al de cert |
| Venta prueba → **EMITIDA** + folio productivo | ☐ | `sale_id` solo bitácora local |
| Portal **producción** folio visible | ☐ | Captura fuera del repo |
| Cola DTE pendiente y reintento | ☐ | DEC-083; supervisor cola DTE |
| Envío boleta adaptador (opcional) | ☐ | R14 `noop` default; [`r14-activacion-complementos-tienda.md`](r14-activacion-complementos-tienda.md) |
| Rollback a `cert` o `fake` probado | ☐ | Anotar en bitácora local |

## Relación R13

Certificación cerrada en repo documental: [`r13-piloto-campo-evidencia.md`](r13-piloto-campo-evidencia.md).  
Folio histórico cert: [`sii-cert-pilot-evidence.md`](sii-cert-pilot-evidence.md) — **no** reutilizar folios cert como evidencia prod.

## Notas

- No commitear folios productivos, RUT receptor, `sale_id` completos ni capturas portal.
- Al **CERRADO** SLICE-266: marcar estado arriba y fechas; sin secretos en el commit de evidencia documental.