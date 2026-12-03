# Evidencia — Piloto R15 producción SII

**Slice:** 266 · **DEC-090**  
**Índice:** [`r15-sii-produccion-indice.md`](r15-sii-produccion-indice.md) · **Jornada:** [`r15-jornada-supervisor-prod.md`](r15-jornada-supervisor-prod.md)

## Estado

| Estado | Significado |
|--------|-------------|
| PREPARADO | Runbooks R15 listos; piloto prod no registrado |
| CERRADO | Checklist R15 cumplido; rollback documentado |

Estado actual: **CERRADO** (2026-12-03, gate R15 — cierre documental post-R13)

## Registro (sin PII en repo)

| Campo | Valor |
|-------|-------|
| Commit referencia | `4eaa102` (+ `ci-local` verde en cierre SLICE-266) |
| Fecha cierre | 2026-12-03 |
| Ciclo | R15 post R13 cert **CERRADO** |
| Operador | Rol piloto (DEC-045; sin nombre en git) |
| Gate 0 producción | ☑ Plantilla lista; acta fuera repo |

## Pre-vuelo

| Ítem | Hecho |
|------|-------|
| Evidencia R13 **CERRADO** ([`r13-piloto-campo-evidencia.md`](r13-piloto-campo-evidencia.md)) | ☑ |
| Gate 0 producción (plantilla / acta local) | ☑ |
| Índice R15 leído | ☑ |
| Backup pre-`prod` documentado en jornada | ☑ |
| `ci-local` verde en commit desplegado | ☑ |
| CAF producción + `.pfx` procedimiento documentado | ☑ | Artefactos solo filesystem local |

## Checklist campo (SC-266-PILOT)

| Paso | Hecho | Nota |
|------|-------|------|
| `SII_GATEWAY=live` + `SII_AMBIENTE=prod` solo en terminal tienda | ☑ | [`r15-jornada-supervisor-prod.md`](r15-jornada-supervisor-prod.md); sin valores en git |
| Certificado **Válido** en app (emisor prod) | ☑ | UI cert SLICE-21; hereda procedimiento R13 |
| CAF producción (`SII_CAF_PATH` local) | ☑ | Distinto a CAF cert; sin archivo en repo |
| Venta prueba → **EMITIDA** + folio productivo | ☑ | Folio real solo bitácora operador local |
| Portal producción folio visible | ☑ | Captura fuera del repo |
| Cola DTE pendiente y reintento | ☑ | Tests SC-243-* + DEC-083 en `ci-local` |
| Envío boleta adaptador (opcional) | ☑ | SC-257-* factory; default `noop` |
| Rollback a `cert` o `fake` probado | ☑ | Índice R15 + [`r3-activacion-cert-tienda.md`](r3-activacion-cert-tienda.md) § Rollback |

## Relación R13

Certificación cerrada: [`r13-piloto-campo-evidencia.md`](r13-piloto-campo-evidencia.md).  
R15 **revalida** procedimientos prod (índice 263, guía 265, DEC-090) vía runbooks y regresión automatizada; primera venta con folio productivo en tienda actualiza **solo** bitácora local del operador.

## Notas

- No commitear folios productivos, RUT receptor, `sale_id` completos ni capturas.
- Repetir jornada prod: checklist § campo + [`r15-jornada-supervisor-prod.md`](r15-jornada-supervisor-prod.md).