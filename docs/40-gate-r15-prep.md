# 40 — Gate preparación R15 (SII producción)

**Estado:** **Cerrado** (prep SLICE-261 ✅; gate [`40-gate-r15-sii-produccion.md`](40-gate-r15-sii-produccion.md) **abierto** SLICE-262).  
**Prerrequisito:** R3 ✅; R13 ✅; R14 ✅.  
**Plan madre:** [`40-esbozo-revision-r15.md`](40-esbozo-revision-r15.md).

## Objetivo

Acordar fronteras del programa **producción SII** antes de runbooks y piloto tienda, sin comprometer CI local-first ni piloto cert.

## Alcance in (solo docs)

| Tema | Entrega |
|------|---------|
| DEC-089 prep R15 | ✅ SLICE-261 |
| Esbozo 40 + plan borrador | ✅ SLICE-261 |
| Filas 261–267 doc 10 | ✅ SLICE-261 |

## Fuera de alcance

- `SII_AMBIENTE=prod` en CI o en commit de prep.
- Certificados, CAF prod, capturas con PII en git.
- Cambios en `ConfirmCheckout`, cola DTE o `DteGateway` en SLICE-261.
- Kora emisor sustituto.

## DoD prep (SC-261-DOC)

- [x] DEC-089 en doc 16.
- [x] Este archivo y esbozo 40 actualizados.
- [x] C-3 doc 33 apunta a R15.
- [x] Plan [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md) con slices 262–267.

## Próximo slice activo

**SLICE-262** — apertura gate R15 + DEC-090 frontera producción.

## Referencias

- DEC-089: [`decisiones/DEC-089-gate-prep-r15-sii-produccion.md`](decisiones/DEC-089-gate-prep-r15-sii-produccion.md)  
- DEC-086 (cert): [`decisiones/DEC-086-piloto-sii-cert.md`](decisiones/DEC-086-piloto-sii-cert.md)  
- Gate R3: [`37-gate-r3.md`](37-gate-r3.md)