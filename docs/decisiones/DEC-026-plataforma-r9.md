# DEC-026 — Plataforma objetivo POS (R9)

**Estado:** ✅ Decidido (gate SLICE-221, 2026-12-02)  
**Prioridad:** P1  
**Slice:** 221  
**Relacionado:** [DEC-026…037 (borrador)](DEC-026-037-r9.md), [Bloque B companion](22-plan-companion-web.md)

## Decisión

1. **Caja y backoffice en tienda:** `apps/pos_app` en **Windows desktop** (Flutter Windows) es la **plataforma canónica** de producto en R9.
2. **Escaneo móvil:** complementos en **Android** — `companion_html` (producción), `scanner_companion` (APK escáner), `companion_web` (legacy PWA). Conectan al POS por LAN; no reemplazan la app de caja.
3. **Fuera de R9:** portar el POS completo a teléfono/tablet Android o iOS; builds móviles de `pos_app` no son objetivo de release ni prueba obligatoria en gate R9.

## Alternativas descartadas

| Alternativa | Motivo |
|-------------|--------|
| Android-first para caja | Teclado, impresora, pantalla y sesión larga favorecen PC; discovery barrio ya apunta a PC en mostrador |
| Paridad Win/Android en `pos_app` | Duplica QA y UX sin RF que lo exija en R9 |
| Companion BLE como default | DEC en Bloque B; LAN HTTP es canónico (doc 22) |

## Matriz de artefactos

| Artefacto | Plataforma | Rol R9 |
|-----------|------------|--------|
| `pos_app` | Windows | Caja, inventario, catálogo, reportes |
| `companion_html` | Android (navegador) | Escanear / foto código en LAN |
| `scanner_companion` | Android APK | Escáner cámara en vivo |
| `companion_web` | Android PWA (HTTPS legacy) | Mantenimiento; no expansión R9 |
| `packages/core` / `adapters` | Agnóstico | Lógica compartida |

## Impacto operativo

| Ámbito | Regla |
|--------|--------|
| CI local | `scripts/ci-local.ps1` — pruebas `pos_app` en host de desarrollo; **release retail** = build Windows |
| Bugs P0/P1 | Reproducir y corregir primero en **Windows** `pos_app` |
| Instalación piloto | Runbook [`r9-platform-windows-pos.md`](../runbooks/r9-platform-windows-pos.md) |
| OpenAPI | Slice **222** (DEC-037); no bloquea 221 |

## Criterio de hecho (SC-221-DOC)

Gate [`31-gate-plataforma-r9.md`](../31-gate-plataforma-r9.md) + acceptance `slice_221_platform_dec026.md`.