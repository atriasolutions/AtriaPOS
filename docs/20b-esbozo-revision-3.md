# 20b — Esbozo revisión 3 (SII / Kora)

**Estado:** **programa R3 cerrado** — slices 242–248 ✅; gate [`37-gate-r3.md`](37-gate-r3.md); plan [`21-plan-revision-3.md`](21-plan-revision-3.md).  
**Prerrequisito:** R12 ✅, A-2 ✅ (SLICE-240); revisión 2 cerrada — **cumplido** (acta 19 §12, SLICE-77).  
**No forma parte de la revisión 2** ([`20-plan-revision-2-atria-pos.md`](20-plan-revision-2-atria-pos.md)).

---

## Objetivo

Integrar la **emisión de boletas hacia el SII** como canal **Kora**, complemento del núcleo POS, en una tercera revisión del programa.

## Relación con documentación vigente

- [`14-nucleo-y-complementos-kora.md`](14-nucleo-y-complementos-kora.md): el POS revisión 1 opera con `DteGateway` propio y Kora como complemento opcional.
- Revisión 3 requerirá **DEC** (doc 16+) sobre:
  - frontera Kora vs adaptador local;
  - coexistencia con cola DTE y piloto revisión 1;
  - datos operativos del turno en POS vs emisor en Kora.

## Fuera de este esbozo

- Orden de slices, contratos API y RF definitivos.
- Compromiso de fechas o ambientes SII.

## Temas candidatos R3 (sin orden ni fechas)

| Área | Notas |
|------|--------|
| `DteGateway` SII certificación / producción | Fuera de piloto fake; certificados fuera del repo |
| Cola DTE y reintentos productivos | Coexistencia con venta local-first |
| Canal Kora emisor | Opcional; no sustituir checkout núcleo |
| Evidencia y runbooks SII | Extender piloto R10, no automatizar secretos |
| RF-052 post-live | Solo tras gateway DTE real (doc 33 C-1) |

## Exclusiones hasta nuevo DEC

- Transbank terminal live (programa aparte).
- Fiado, loyalty, cotizaciones.
- ERP / cadena / omnicanal.

## Próximo paso

**Producción SII:** programa R15 **cerrado** — [`40-plan-sii-produccion.md`](40-plan-sii-produccion.md) (261–267, DEC-089–090). Operación tienda: runbooks `r15-*`. Certificación: R13.