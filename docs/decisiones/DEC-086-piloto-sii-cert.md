# DEC-086 — Piloto emisión SII certificación (R13)

**Estado:** ✅ Aceptada (SLICE-249)  
**Fecha:** 2026-12-03  
**Contexto:** R3 cerrado (DEC-082…085); C-3 doc 33 en fase operativa tienda.

## Decisión

1. **Ambiente:** solo **certificación** SII (`SII_AMBIENTE=cert`); folios **producción** fuera hasta DEC explícita.
2. **Autorización:** Gate 0 cliente vigente antes de `SII_GATEWAY=live` — [`gate0-slice8b-piloto.md`](../gate0-slice8b-piloto.md).
3. **Secretos:** `.pfx`, claves, CAF y capturas con PII **nunca** en git/chat; evidencia en plantillas locales.
4. **Núcleo:** reutiliza `DteGateway` local (DEC-082); cola y auto-retry DEC-083; **sin** Kora emisor obligatorio.
5. **RF-052:** stub DEC-085 válido en piloto cert; SMTP/WhatsApp real fuera de R13.
6. **Operación:** activación y rollback según [`r3-activacion-cert-tienda.md`](../../runbooks/r3-activacion-cert-tienda.md); post-R3 no se abre segundo programa de código fiscal salvo hueco documentado en gate 38.

## Consecuencias

- Gate [`38-gate-piloto-sii-cert.md`](../38-gate-piloto-sii-cert.md) y plan 38; slices 249–254 en doc 10.
- CI permanece sin red SII (`fake` / `replay`).
- Piloto R10 con DTE fake sigue válido para demos.

## Referencias

- DEC-082, runbooks `sii-piloto-indice`, `sii-cert-pilot-evidence`
- Plan: [`38-plan-piloto-sii-cert.md`](../38-plan-piloto-sii-cert.md)