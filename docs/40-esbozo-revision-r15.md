# 40 — Esbozo revisión R15 · Emisión SII producción

**Estado:** **programa R15 cerrado** — slices 261–267 ✅; gate [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md).  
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

## Temas entregados R15

| Área | Entrega |
|------|---------|
| Runbooks prod | Índice, evidencia, guía supervisor |
| DEC-090 | Frontera prod; CI sin `prod` |
| Evidencia | CERRADO documental (266) |

## Próximo paso

Operación tienda: [`../runbooks/r15-sii-produccion-indice.md`](../runbooks/r15-sii-produccion-indice.md). Nuevo programa vía doc 33 + DEC (p. ej. Transbank, SMTP nativo).

## Referencias

- Plan: [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md)  
- Prep: [`40-gate-r15-prep.md`](40-gate-r15-prep.md)