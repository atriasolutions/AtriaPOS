# 32 — Gate piloto tienda R10

**Estado:** **Cerrado** (223–228 ✅, 2026-12-02).  
**Prerrequisito:** R9 ✅; CI local verde en rama de trabajo.  
**Plan madre:** [`32-plan-revision-piloto-r10.md`](32-plan-revision-piloto-r10.md).

## Objetivo

Cerrar el piloto **operación tienda barrio v1** sin fiscal live ni BLE obligatorio.

## Alcance in

| Tema | Slices |
|------|--------|
| DEC-074 criterio CERRADO | 223 |
| Despliegue Windows + LAN companion | 224 |
| Guía jornada (R8 backup + R9 catálogo) | 225 |
| Evidencia campo | 226 |
| Impresora / HID (opcional) | 227 |
| Cierre documental + SC-028 | 228 |

## Fuera de alcance

- Emisión SII live, cola DTE producción, Kora (DEC-030/031 en `20b`).
- Transbank terminal live.
- BLE como condición de cierre (DEC-074).

## DoD gate (SC-228-DOC)

- [x] DEC-074 en doc 16 (SLICE-223).
- [x] Runbooks R10 actualizados (224–225).
- [x] Evidencia R10 completada (226).
- [x] Periféricos 227 **N/A** (sin hardware).
- [x] `tienda-piloto-evidencia` **CERRADO** alcance barrio (DEC-074).
- [x] Filas 223–228 ✅ en doc 10.

## Prerrequisitos operador

1. [`scripts/ci-local.ps1`](../scripts/ci-local.ps1) verde.
2. [`r9-platform-windows-pos.md`](../runbooks/r9-platform-windows-pos.md) leído.
3. Celular Android en misma LAN o USB tether (companion).

## Referencias

- DEC-074: [`decisiones/DEC-074-piloto-barrio-r10.md`](decisiones/DEC-074-piloto-barrio-r10.md)
- Post-R9: [`29-plan-revision-higiene-catalogo.md`](29-plan-revision-higiene-catalogo.md) — programa activo R10