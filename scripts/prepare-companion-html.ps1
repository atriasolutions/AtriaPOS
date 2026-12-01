# Verifica companion_html y vendor zxing-wasm (SLICE-201).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$htmlApp = Join-Path $root 'apps\companion_html'
$index = Join-Path $htmlApp 'index.html'
$vendorWasm = Join-Path $htmlApp 'vendor\zxing-wasm\reader\zxing_reader.wasm'

if (-not (Test-Path $index)) {
    Write-Host "No se encontró $index" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $vendorWasm)) {
    Write-Host '== companion_html: vendor zxing-wasm ==' -ForegroundColor Cyan
    Push-Location $htmlApp
    npm ci 2>$null
    if ($LASTEXITCODE -ne 0) { npm install }
  if ($LASTEXITCODE -ne 0) { Pop-Location; exit $LASTEXITCODE }
    New-Item -ItemType Directory -Path vendor\zxing-wasm -Force | Out-Null
    Copy-Item -Recurse -Force 'node_modules\zxing-wasm\dist\*' 'vendor\zxing-wasm\'
    Pop-Location
}

Write-Host ''
Write-Host 'Companion HTML listo:' -ForegroundColor Green
Write-Host "  $htmlApp"
Write-Host ''
Write-Host 'Arrancar POS (desde la raíz del repo):' -ForegroundColor Yellow
Write-Host @"
  cd apps\pos_app
  flutter run -d windows
"@
Write-Host ''
Write-Host 'Celular: misma WiFi que el PC. QR http://{IP}:8765/c/{codigo}' -ForegroundColor Yellow
Write-Host 'Smoke PC: .\scripts\verify-companion-lan.ps1' -ForegroundColor Yellow
Write-Host 'HTTPS legacy: COMPANION_LAN_TLS=true + prepare-companion-pwa.ps1' -ForegroundColor Yellow