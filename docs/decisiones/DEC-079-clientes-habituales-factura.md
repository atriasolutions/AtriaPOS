# DEC-079 — Clientes habituales en factura (SLICE-237)

**Estado:** aceptado  
**RF:** RF-097 ext.  
**Slice:** SLICE-237

## Decisión

- Los receptores se persisten al confirmar factura (comportamiento SLICE-150).
- En cobro, `listInvoiceCustomers` expone la lista completa por tienda a roles con `Permission.vender`.
- Selección en UI rellena el formulario receptor; no hay pantalla de administración ni borrado masivo en MVP.
- Sin saldo de cliente, puntos ni historial de ventas.

## Alternativas descartadas

- Módulo CRM / alta manual de clientes — fuera del marco Atria POS barrio.
- Solo autocompletar RUT sin lista — insuficiente para cajero sin memorizar RUTs.

## Consecuencias

- Tabla `invoice_customers` sin columna de favoritos; orden alfabético por razón social.