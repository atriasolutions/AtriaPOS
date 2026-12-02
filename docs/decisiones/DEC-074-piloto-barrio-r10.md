# DEC-074 — Alcance cierre piloto barrio v1 (R10)

**Estado:** ✅ Decidido (gate SLICE-223, 2026-12-02)  
**Prioridad:** P1  
**Slice:** 223  
**Nota:** el plan R10 mencionaba DEC-039; en [`16-registro-decisiones.md`](../16-registro-decisiones.md) DEC-039 es histórico Gate 1 — esta decisión usa **DEC-074**.

## Decisión

1. **Cierre piloto agregado** ([`tienda-piloto-evidencia.md`](../../runbooks/tienda-piloto-evidencia.md)) en alcance **barrio v1** no exige piloto BLE formal (SLICE-50) si **companion LAN HTTP+foto** está validado (acceptance SLICE-202 **CERRADO**).
2. **Escaneo canónico en piloto:** companion HTML / emparejamiento QR (DEC-061, DEC-059, slices 198–202) sobre **Windows** POS (DEC-026).
3. **DTE:** `FakeDteGateway` / replay suficiente para R10; **SII live** y **Transbank live** fuera del gate.
4. **BLE:** track opcional post-R10; no bloquea SC-028 global bajo esta DEC.

## Alternativas descartadas

| Alternativa | Motivo |
|-------------|--------|
| Mantener BLE obligatorio para CERRADO | Companion foto ya cubre RF-098 en barrio; BLE legacy costoso en piloto |
| Exigir fiscal live en piloto tienda | Programa R3 (`20b`); riesgo certificados |

## Criterio CERRADO (evidencia agregada)

- Demo fake previamente validada (SLICE-53).
- Companion LAN piloto CERRADO (SLICE-202) o revalidación jornada R10 (SLICE-226).
- Evidencia R10 + backup smoke documentados (SLICE-225–226).
- Periféricos ticket/HID: ejecutados o **N/A** (SLICE-227).

## Referencias

- Gate: [`32-gate-piloto-tienda-r10.md`](../32-gate-piloto-tienda-r10.md)
- Plan: [`32-plan-revision-piloto-r10.md`](../32-plan-revision-piloto-r10.md)