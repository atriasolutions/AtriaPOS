# SLICE-227 — Periféricos R8 piloto o N/A

## SC-227-PILOT-01

```gherkin
Dado gate R10 slice 227
Cuando no hay impresora ni cuña HID en tienda
Entonces runbook R8 declara N/A ticket y HID
```

## SC-227-PILOT-02

```gherkin
Dado backup ya probado en R10
Entonces export y restore no requieren hardware R8 adicional
```

**Declaración N/A:** impresora y HID — 2026-12-02, gate R10 (código disponible para piloto posterior).

Evidencia: `runbooks/r8-ticket-backup-hid-pilot.md`, `runbooks/r10-piloto-evidencia.md`.