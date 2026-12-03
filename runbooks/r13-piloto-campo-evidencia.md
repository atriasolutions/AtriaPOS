# Evidencia — Piloto R13 certificación SII

**Slice:** 253 · **DEC-086**  
**Índice:** [`r13-piloto-sii-cert-indice.md`](r13-piloto-sii-cert-indice.md) · **Jornada:** [`r13-jornada-supervisor-cert.md`](r13-jornada-supervisor-cert.md)

## Estado

| Estado | Significado |
|--------|-------------|
| PREPARADO | Runbooks R13 listos; piloto campo no registrado |
| CERRADO | Checklist R13 cumplido; rollback documentado |

Estado actual: **PREPARADO** (plantilla SLICE-251; cierre en SLICE-253)

## Registro (sin PII en repo)

| Campo | Valor |
|-------|-------|
| Commit referencia | _(completar al cerrar SLICE-253)_ |
| Fecha cierre | |
| Ciclo | R13 post gate R3 |
| Operador | Rol piloto (DEC-045; sin nombre en git) |

## Pre-vuelo

| Ítem | Hecho |
|------|-------|
| Gate 0 vigente | ☐ |
| Índice R13 leído | ☐ |
| Backup pre-`live` | ☐ |
| `ci-local` verde en commit desplegado | ☐ |

## Checklist campo (SC-253-PILOT)

| Paso | Hecho | Nota |
|------|-------|------|
| `SII_GATEWAY=live` + `SII_AMBIENTE=cert` en terminal local | ☐ | Sin valores en git |
| Certificado **Válido** en app | ☐ | |
| Venta prueba → **EMITIDA** + folio | ☐ | `sale_id` en bitácora **local** |
| Portal certificación folio visible | ☐ | Captura fuera del repo |
| Cola DTE pendiente y reintento (opcional) | ☐ | DEC-083 |
| Envío boleta stub post-cobro (opcional) | ☐ | DEC-085 |
| Rollback a `fake` probado | ☐ | |

## Herencia SLICE-37

Emisión cert histórica documentada en [`sii-cert-pilot-evidence.md`](sii-cert-pilot-evidence.md) (**CERRADO** 2026-11-19).  
R13 exige **revalidar** checklist post-R3 (cola, auto-retry, envío boleta) en jornada de tienda o marcar filas heredadas en bitácora local del operador.

## Notas

- No commitear folios, `sale_id` completos ni capturas.
- Cierre SLICE-253: cambiar estado a **CERRADO** solo cuando el operador complete la tabla sin subir secretos.