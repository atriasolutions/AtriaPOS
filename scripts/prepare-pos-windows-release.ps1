# SC-224-OPS — Copia kit Release Windows para despliegue en tienda (sin instalador MSI).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$app = Join-Path $root 'apps\pos_app'
$release = Join-Path $app 'build\windows\x64\runner\Release'

if (-not (Test-Path $release)) {
    Write-Host 'Ejecutar primero: cd apps\pos_app; flutter build windows --release' -ForegroundColor Yellow
    exit 1
}

$stamp = Get-Date -Format 'yyyyMMdd'
$destName = "AtriaPOS-Windows-$stamp"
$dest = Join-Path $root "dist\$destName"

New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse $release $dest

$readme = @"
Atria POS — kit Windows (SLICE-224)
===================================
1. Copiar esta carpeta al PC de caja.
2. Ejecutar pos_app.exe (o el .exe principal del runner).
3. Firewall: permitir TCP 8765 (companion LAN) — ver runbooks/r9-platform-windows-pos.md
4. Sin secretos ni certificados en esta carpeta.
"@
Set-Content -Path (Join-Path $dest 'LEAME-R10.txt') -Value $readme -Encoding UTF8

Write-Host "Kit listo: $dest" -ForegroundColor Green
exit 0