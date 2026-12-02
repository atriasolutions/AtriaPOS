# SLICE-224 — Kit despliegue Windows (R10)

## SC-224-OPS-01

```gherkin
Dado runbook r9-platform-windows-pos
Entonces incluye checklist pre-vuelo, firewall 8765 y COMPANION_LAN_HOST
```

## SC-224-OPS-02

```gherkin
Dado scripts/prepare-pos-windows-release.ps1
Cuando existe build windows release
Entonces copia kit a dist/ con LEAME-R10
```

Evidencia: `runbooks/r9-platform-windows-pos.md`, `scripts/prepare-pos-windows-release.ps1`.