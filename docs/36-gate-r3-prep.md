# 36 — Gate preparación R3 (fiscal / Kora)

**Estado:** **Abierto** — preparación documental (SLICE-241 ✅ doc, implementación **fuera**).  
**Prerrequisito:** R12 ✅ (235–239, [`35-gate-r12.md`](35-gate-r12.md)), A-2 ✅ (SLICE-240).  
**Plan madre:** [`20b-esbozo-revision-3.md`](20b-esbozo-revision-3.md).

## Objetivo

Acordar alcance y fronteras del programa fiscal/Kora **antes** de slices con SII live, sin comprometer piloto local-first.

## Alcance in (solo docs)

| Tema | Entrega |
|------|---------|
| DEC-081 frontera R3 | ✅ SLICE-241 |
| Ampliación esbozo 20b (temas y exclusiones) | ✅ SLICE-241 |
| Deferral RF-052 (C-1) explícito | ✅ doc 33 / este gate |
| Fila doc 10 SLICE-241 | ✅ |

## Fuera de alcance

- Certificados SII en repo, credenciales, ambientes producción.
- Implementación `DteGateway` live, cola DTE productiva, integración Kora obligatoria.
- RF-052 correo/WhatsApp sin DTE live.
- Nuevos RF de CRM, ERP u omnicanal.

## DoD gate prep (SC-241-DOC)

- [x] DEC-081 en doc 16.
- [x] Este archivo y 20b actualizados.
- [x] C-1 y C-3 reflejados en doc 33.
- [ ] `21-plan-revision-3.md` con orden de slices (siguiente hito post-241).

## Próximo programa sugerido

1. Redactar **`21-plan-revision-3.md`** (slices DEC + contratos).  
2. Primer slice implementación fiscal solo tras gate prep cerrado y piloto acordado.

## Referencias

- DEC-081: [`decisiones/DEC-081-r3-gate-prep.md`](decisiones/DEC-081-r3-gate-prep.md)  
- Backlog: [`33-backlog-marco-nucleo.md`](33-backlog-marco-nucleo.md)  
- Núcleo/Kora: [`14-nucleo-y-complementos-kora.md`](14-nucleo-y-complementos-kora.md)