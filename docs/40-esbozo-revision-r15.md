# 40 — Esbozo revisión R15 · Emisión SII producción

**Estado:** **gate abierto** — DEC-089 (261) + DEC-090 (262); operación 263–267.  
**Prerrequisito:** R3 ✅; R13 piloto cert ✅; R14 complementos ✅.  
**Backlog:** C-3 doc [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md).

## Objetivo

Planificar la **activación controlada** de folios y emisión DTE en ambiente **producción SII**, reutilizando `DteGateway` núcleo (DEC-082) y runbooks R3/R13 — sin secretos en el repositorio.

## Relación con programas cerrados

| Programa | Aporte a R15 |
|----------|----------------|
| R3 (242–248) | Cola, auto-retry, modos gateway, RF-052 stub |
| R13 (249–254) | Evidencia cert, jornada supervisor, plantillas |
| R14 (255–260) | Boleta/webhook opcionales; no sustituyen DTE núcleo |

## Fuera del esbozo

- Kora como emisor obligatorio.
- Transbank live, fiado, ERP.
- SMTP/WhatsApp nativo en núcleo (sigue adaptadores R14).
- Automatización de certificados o CAF en CI.

## Temas candidatos R15

| Área | Notas |
|------|--------|
| `SII_AMBIENTE=prod` | DEC-090; solo tienda con Gate 0 |
| CAF producción | Filesystem; nunca en git |
| Rollback a cert/fake | Paridad con R13 |
| Evidencia primer folio prod | Plantilla local; sin PII en repo |
| Cola DTE en prod | Misma semántica DEC-083; observabilidad ops |

## Exclusiones vigentes (DEC-090)

- Código que fuerce prod en tests CI.
- Cambios de contrato API-00x sin ADR.
- Segundo gateway fiscal paralelo sin DEC.

## Próximo paso

**SLICE-267** — cierre gate R15. Evidencia: [`../runbooks/r15-piloto-campo-evidencia.md`](../runbooks/r15-piloto-campo-evidencia.md) **CERRADO**.

## Referencias

- Prep: [`40-gate-r15-prep.md`](40-gate-r15-prep.md)  
- Plan: [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md)  
- Activación cert: [`../runbooks/r3-activacion-cert-tienda.md`](../runbooks/r3-activacion-cert-tienda.md)