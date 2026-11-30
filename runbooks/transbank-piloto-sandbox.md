# Piloto Transbank — sandbox R6 Ola 3

**Estado:** Driver HTTP (185) y UI cobro terminal (186) en repo; piloto hardware con agente local  
**Relacionado:** DEC-072, SLICE-185/186

## Objetivo

Validar flujo POS → terminal sandbox → confirmación venta con voucher en auditoría, sin bloquear cobro manual.

## Prerrequisitos

- Ola 1 cerrada (medios manuales estables).
- Perfil tienda con `transbankEnabled: true` (dueno).
- Credenciales sandbox en variables locales (**no** en repo ni chat).
- Agente/driver escuchando en URL sandbox (default `http://127.0.0.1:8091`).
- App compilada con `--dart-define=TRANSBANK_GATEWAY=sandbox` y opcional `TRANSBANK_SANDBOX_URL=…`.

## Agente HTTP (contrato v1)

| Método | Ruta | Notas |
|--------|------|--------|
| POST | `/v1/charges` | Body JSON alineado a API-015 (`storeId`, `saleDraftId`, `amountClp`, `paymentMethodHint` opcional) |

Respuesta: `status` `APROBADO` \| `RECHAZADO` \| `TIMEOUT`, más `voucherRef` / `message` según doc 07.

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