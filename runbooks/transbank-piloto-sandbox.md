# Piloto Transbank — sandbox R6 Ola 3

**Estado:** ✅ Gate SLICE-183 cerrado 2026-11-30 (piloto pendiente hasta SLICE-185/186)  
**Relacionado:** DEC-072, SLICE-185/186

## Objetivo

Validar flujo POS → terminal sandbox → confirmación venta con voucher en auditoría, sin bloquear cobro manual.

## Prerrequisitos

- Ola 1 cerrada (medios manuales estables).
- Perfil tienda con `transbankEnabled: true` (dueno).
- Credenciales sandbox en variables locales (**no** en repo ni chat).

## Checklist piloto

| Paso | Evidencia |
|------|-----------|
| Configurar driver sandbox en dispositivo piloto | Foto/config sin secretos |
| Venta simple solo débito terminal | `sale_id` + voucher ref en auditoría PAGOS |
| Venta rechazada en terminal | No hay venta confirmada |
| Flag OFF | Botón terminal ausente; manual OK |
| Combinado efectivo + terminal | Monto terminal = saldo tras efectivo |

## Rollback

- `PATCH` perfil `transbankEnabled: false`.
- Cobro manual débito/crédito sigue operativo (`cardPaymentCheckout`).

## Checklist hardware piloto (SC-183-DOC-01)

| Ítem | Verificación |
|------|----------------|
| Terminal sandbox compatible con driver SLICE-185 | Modelo y firmware anotados en acta (sin serial expuesto en repo) |
| Red POS ↔ terminal (USB / LAN) | Latencia aceptable; sin bloqueo firewall en puerto driver |
| POS Windows piloto con flag `transbankEnabled` | Perfil dueño; feature `transbankIntegration` efectiva |
| Caja abierta y sesión cajero | Misma tienda que configuración terminal |
| Evidencia foto terminal + pantalla venta | Sin datos de tarjeta ni credenciales en imagen |

## Fuera de alcance piloto

- Conciliación automática end-of-day.
- Producción con certificación comercial Transbank (acta separada).