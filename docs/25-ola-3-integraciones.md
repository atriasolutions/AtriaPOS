# 25 — Ola 3 · Integraciones y presets rubro

**Revisión:** R6 · **Slices:** 183–188  
**Maestro:** [`25-plan-revision-operacion-comercial.md`](25-plan-revision-operacion-comercial.md)

## Objetivo demo

Con `transbankEnabled` en perfil tienda, el cajero cobra con **terminal sandbox**, queda **voucher** en auditoría PAGOS, y el dueño aplica preset **Retail alimentos** en un clic.

## Prerrequisitos

- Ola 1 y Ola 2 cerradas en código (`main`).
- Gate Ola 3 (SLICE-183) y [DEC-072](decisiones/DEC-072-transbank-r6.md).
- Runbook: [`runbooks/transbank-piloto-sandbox.md`](../runbooks/transbank-piloto-sandbox.md).
- Contrato **API-015** en doc 07 (core SLICE-184; adapter SLICE-185).

## Slices y DoD

| Slice | Capa | Entregable | DoD |
|-------|------|------------|-----|
| 183 | Docs/Ops | Gate + runbook sandbox | SC-183-DOC-01; checklist hardware |
| 184 | Core | `PaymentTerminalGateway` | Puerto async; idempotencia por `saleId`; fallback manual |
| 185 | Adapters | Driver Transbank sandbox | Flag ON; no rompe `cardPaymentCheckout` manual |
| 186 | App | Flujo UI terminal | Solo si feature efectivo; voucher opcional en venta |
| 187 | Core/Docs | Presets rubro | Bundles DEC-067 overrides; doc 24 §fase 2 |
| 188 | App | UI «Aplicar preset» dueño | Diff confirmación; auditoría CONFIG |

## Diseño terminal (DEC-072)

```mermaid
sequenceDiagram
  participant UI as CheckoutUI
  participant Sale as SaleService
  participant Core as ConfirmCheckout
  participant Term as PaymentTerminalGateway
  UI->>Sale: iniciar cobro terminal
  Sale->>Term: charge(amountClp, saleDraftId)
  Term-->>Sale: approved voucherRef
  Sale->>Core: confirmCheckout payments
  Core-->>UI: CheckoutResponse
```

- **Separación:** `transbankIntegration` ≠ `cardPaymentCheckout` (manual débito/crédito).
- **Idempotencia:** reintento con mismo `saleDraftId` no duplica cargo.
- **Conciliación v1:** manual — operador compara voucher con monto; registro en auditoría PAGOS.
- **Flag OFF:** flujo actual sin terminal.

## Presets (SLICE-187–188)

Reutilizar tabla doc 24:

| PresetId | Overrides típicos |
|----------|-------------------|
| `retail_alimentos` | guía/lote, caducidad, DTE ON, inventario cierre |
| `farmacia` | caducidad, auditoría, DTE ON |
| `servicios` | factura/cobro ON; inventario liviano OFF |
| `mayorista` | factura, guía/lote, seller code según operación |

Implementación: `PATCH` atajo que aplica bundle conocido sin nuevo `posTemplateId`.

## Tests mínimos

| ID | Comportamiento |
|----|----------------|
| SC-184-01 | Gateway fake aprueba cargo y devuelve voucher |
| SC-184-02 | Cargo rechazado → no confirma venta |
| SC-185-01 | Adapter sandbox mockeado en CI (`transbank_sandbox_payment_terminal_gateway_test`) |
| SC-186-UI-01 | Flag OFF oculta botón terminal |
| SC-188-UI-01 | Dueño aplica preset y auditoría CONFIG (`store_operational_preset_ui_e2e_test`) |

**Estado Ola 3:** ✅ Cerrada en código (slices 183–188 en `main`).

## Fuera de Ola 3

- Kora, Mercado Pago, conciliación automática batch.
- Multi-tienda consola central.

## Cierre Ola 3 / R6

Commit sugerido: `feat(slice-188): cierre R6 integraciones y presets`. Acta breve en doc 19 o anexo R6.