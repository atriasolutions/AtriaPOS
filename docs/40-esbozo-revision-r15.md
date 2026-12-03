# 40 — Esbozo revisión R15 · Emisión SII producción

**Estado:** **prep abierto** — SLICE-261 (DEC-089); implementación tras gate 40 (SLICE-262+).  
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
| `SII_AMBIENTE=prod` | Solo tienda con Gate 0 y DEC-090 |
| CAF producción | Filesystem; nunca en git |
| Rollback a cert/fake | Paridad con R13 |
| Evidencia primer folio prod | Plantilla local; sin PII en repo |
| Cola DTE en prod | Misma semántica DEC-083; observabilidad ops |

## Exclusiones hasta DEC-090 (SLICE-262)

- Código que fuerce prod en tests CI.
- Cambios de contrato API-00x sin ADR.
- Segundo gateway fiscal paralelo sin DEC.

## Próximo paso

**SLICE-262** — plan autorizado, DEC-090 frontera y apertura [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md).

## Referencias

- Prep: [`40-gate-r15-prep.md`](40-gate-r15-prep.md)  
- Plan borrador: [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md)  
- Activación cert: [`../runbooks/r3-activacion-cert-tienda.md`](../runbooks/r3-activacion-cert-tienda.md)