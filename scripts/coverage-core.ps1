# SLICE-268 — cobertura líneas packages/core (RNF-030, umbral 80 %)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$core = Join-Path $root 'packages\core'
$threshold = 80.0

Set-Location $core
dart pub get
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$covDir = Join-Path $core 'coverage'
if (Test-Path $covDir) {
    Remove-Item -Recurse -Force $covDir
}

dart test --coverage=coverage
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

dart pub global activate coverage
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$lcov = Join-Path $covDir 'lcov.info'
$pkgConfig = Join-Path $core '.dart_tool\package_config.json'
$formatArgs = @(
    'pub', 'global', 'run', 'coverage:format_coverage',
    '--lcov',
    '--in=coverage',
    "--out=$lcov",
    '--report-on=lib'
)
if (Test-Path $pkgConfig) {
    $formatArgs += "--packages=$pkgConfig"
}
dart @formatArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
if (-not (Test-Path $lcov)) {
    Write-Host "FAILED: no se genero $lcov" -ForegroundColor Red
    exit 1
}

$lf = 0
$lh = 0
Get-Content -LiteralPath $lcov | ForEach-Object {
    if ($_ -match '^LF:(\d+)') { $lf += [int]$Matches[1] }
    if ($_ -match '^LH:(\d+)') { $lh += [int]$Matches[1] }
}
if ($lf -eq 0) {
    Write-Host 'FAILED: LCOV sin lineas (LF=0)' -ForegroundColor Red
    exit 1
}
$pct = [math]::Round((100.0 * $lh / $lf), 1)
Write-Host "Cobertura core lib/: $lh / $lf lineas = $pct% (umbral $threshold%)"
if ($pct -lt $threshold) {
    Write-Host "FAILED: cobertura $pct% < $threshold%" -ForegroundColor Red
    exit 1
}
Write-Host "OK cobertura core >= $threshold%" -ForegroundColor Green
exit 0
