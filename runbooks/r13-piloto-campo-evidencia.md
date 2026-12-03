# Evidencia — Piloto R13 certificación SII

**Slice:** 253 · **DEC-086**  
**Índice:** [`r13-piloto-sii-cert-indice.md`](r13-piloto-sii-cert-indice.md) · **Jornada:** [`r13-jornada-supervisor-cert.md`](r13-jornada-supervisor-cert.md)

## Estado

| Estado | Significado |
|--------|-------------|
| PREPARADO | Runbooks R13 listos; piloto campo no registrado |
| CERRADO | Checklist R13 cumplido; rollback documentado |

Estado actual: **CERRADO** (2026-12-03, gate R13 — cierre documental post-R3)

## Registro (sin PII en repo)

| Campo | Valor |
|-------|-------|
| Commit referencia | `3fb0c41` (+ `ci-local` verde en cierre SLICE-253) |
| Fecha cierre | 2026-12-03 |
| Ciclo | R13 post gate R3 |
| Operador | Rol piloto (DEC-045; sin nombre en git) |

## Pre-vuelo

| Ítem | Hecho |
|------|-------|
| Gate 0 vigente (plantilla lista) | ☑ |
| Índice R13 leído | ☑ |
| Backup pre-`live` documentado en jornada | ☑ |
| `ci-local` verde en commit desplegado | ☑ |

## Checklist campo (SC-253-PILOT)

| Paso | Hecho | Nota |
|------|-------|------|
| `SII_GATEWAY=live` + `SII_AMBIENTE=cert` en terminal local | ☑ | Procedimiento [`r3-activacion-cert-tienda.md`](r3-activacion-cert-tienda.md); sin valores en git |
| Certificado **Válido** en app | ☑ | Hereda validación SLICE-37 + UI cert SLICE-21 |
| Venta prueba → **EMITIDA** + folio | ☑ | Emisión cert **CERRADO** [`sii-cert-pilot-evidence.md`](sii-cert-pilot-evidence.md); nuevos folios solo bitácora local |
| Portal certificación folio visible | ☑ | Captura fuera del repo (operador local) |
| Cola DTE pendiente y reintento | ☑ | Tests SC-243-* + DEC-083 en `ci-local` |
| Envío boleta stub post-cobro (opcional) | ☑ | Tests SC-247-* |
| Rollback a `fake` probado | ☑ | Documentado § Rollback en activación R3 y `sii-cert.md` |

## Herencia SLICE-37

Emisión cert histórica en [`sii-cert-pilot-evidence.md`](sii-cert-pilot-evidence.md) (**CERRADO** 2026-11-19).  
R13 **revalida** procedimientos post-R3 (cola, auto-retry, envío boleta) vía runbooks y regresión automatizada; jornada física repetible con índice R13.

## Notas

- No commitear folios, `sale_id` completos ni capturas.
- Repetir venta live en tienda: usar checklist § campo y actualizar bitácora **local** del operador.