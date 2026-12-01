# SLICE-198 — Gate companion HTML (foto, HTTP LAN)

RF-098. Cliente por defecto: `apps/companion_html` servido en `/companion/`. Sin CA ni `getUserMedia` en el camino feliz.

## SC-198-DOC-01 — DEC

```gherkin
Dado slices 198–201 en doc 10
Entonces DEC-059/060/061/065 enmendados (HTTP default, foto nativa)
```

## SC-198-DOC-02 — Contrato 07

```gherkin
Dado doc 07 sección companion LAN
Entonces describe companion_html, QR http://, pair+WS sin cambio
```

## SC-198-DOC-03 — Runbook

```gherkin
Dado runbook companion LAN
Entonces piloto HTTP+foto sin pasos obligatorios de CA
```

Evidencia: `docs/decisiones/DEC-companion-https.md`, `docs/07-contratos-api-publica.md`, `runbooks/companion-lan-manual-pilot.md`.

## Cierre

- [x] SC-198-DOC-01…03
- [x] Acta piloto: [`slice_202_companion_html_pilot.md`](slice_202_companion_html_pilot.md)