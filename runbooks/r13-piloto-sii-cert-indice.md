# Índice — piloto emisión SII certificación (R13)

**Programa:** [`docs/38-plan-piloto-sii-cert.md`](../docs/38-plan-piloto-sii-cert.md) · **Gate:** [`docs/38-gate-piloto-sii-cert.md`](../docs/38-gate-piloto-sii-cert.md) · **DEC-086**.

**Prerrequisitos:** R10 piloto operación **CERRADO** ([`tienda-piloto-evidencia.md`](tienda-piloto-evidencia.md)); R3 núcleo fiscal **cerrado** (cola DTE, gateway modos, RF-052 stub).

**No commitear:** certificados, claves, CAF, capturas portal SII con PII.

## Orden recomendado (SC-250-OPS)

| # | Paso | Documento |
|---|------|-----------|
| 1 | Autorización cliente | [`docs/gate0-slice8b-piloto.md`](../docs/gate0-slice8b-piloto.md) |
| 2 | Repasar modos gateway | [`r3-dte-gateway-modos.md`](r3-dte-gateway-modos.md) |
| 3 | Backup SQLite antes de `live` | [`r10-jornada-piloto.md`](r10-jornada-piloto.md) § backup |
| 4 | Checklist activación en caja | [`r3-activacion-cert-tienda.md`](r3-activacion-cert-tienda.md) |
| 5 | Detalle variables / Fase B | [`sii-cert.md`](sii-cert.md) |
| 6 | Jornada supervisor post-R3 | [`r13-jornada-supervisor-cert.md`](r13-jornada-supervisor-cert.md) |
| 7 | Registrar evidencia R13 | [`r13-piloto-campo-evidencia.md`](r13-piloto-campo-evidencia.md) |

## Relación con índices previos

| Índice | Uso |
|--------|-----|
| [`tienda-piloto-indice.md`](tienda-piloto-indice.md) | Ruta maestro tienda (fake + companion) |
| [`sii-piloto-indice.md`](sii-piloto-indice.md) | Atajos SC-080-03; apunta aquí para ciclo R13 |
| [`sii-cert-pilot-evidence.md`](sii-cert-pilot-evidence.md) | Histórico SLICE-37; plantilla ampliada en R13 |

## Criterio CERRADO R13 (resumen)

- Gate0 + backup + `SII_GATEWAY=live` + `SII_AMBIENTE=cert` solo en terminal local.
- Venta prueba **EMITIDA** con folio (portal validado fuera del repo) **o** revalidación documental con emisión previa SLICE-37 y checklist post-R3 en evidencia R13.
- Cola `PENDIENTE_DTE` probada o documentada (DEC-083).
- Envío boleta stub desde diálogo post-cobro (DEC-085) opcional en misma jornada.
- Rollback a `fake` ejecutado y anotado.

## Rollback rápido

Ver § Rollback en [`r3-activacion-cert-tienda.md`](r3-activacion-cert-tienda.md) y [`sii-cert.md`](sii-cert.md).

## Producción SII (posterior)

Solo tras R13 **CERRADO** y DEC-090: [`r15-sii-produccion-indice.md`](r15-sii-produccion-indice.md).