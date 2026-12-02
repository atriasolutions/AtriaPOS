# SC-222-02 — OpenAPI versionado, sin secretos, paridad rutas doc 07.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$doc07 = Join-Path $root 'docs\07-contratos-api-publica.md'
$spec = Join-Path $root 'docs\openapi\atria-pos-v0.yaml'

if (-not (Test-Path $spec)) {
    Write-Error "Falta $spec — ejecutar scripts/build-openapi-v0.ps1"
}

$yaml = Get-Content $spec -Raw -Encoding UTF8
$forbidden = @(
    'BEGIN PRIVATE KEY',
    'BEGIN CERTIFICATE',
    'api[_-]?key',
    'password\s*:',
    'secret\s*:',
    'sk_live',
    'TRANSBANK_API'
)
foreach ($pat in $forbidden) {
    if ($yaml -imatch $pat) {
        Write-Error "Patrón prohibido en OpenAPI: $pat"
    }
}

if ($yaml -notmatch 'openapi:\s*3\.') {
    Write-Error 'Spec debe declarar openapi 3.x'
}

$text = Get-Content $doc07 -Raw -Encoding UTF8
$pattern = '(?m)^#{3,4} `(?<method>GET|POST|PUT|PATCH|DELETE) (?<path>/[^\s`?]+)'
$docMatches = [regex]::Matches($text, $pattern)
$missing = @()
foreach ($m in $docMatches) {
    $path = $m.Groups['path'].Value
    $esc = [regex]::Escape($path)
    if ($yaml -notmatch "(?m)^\s{2}$esc`:") {
        $missing += $path
    }
}

if ($missing.Count -gt 0) {
    Write-Error ("Rutas en doc 07 ausentes en OpenAPI: " + ($missing -join ', '))
}

Write-Host "OpenAPI OK: $($docMatches.Count) rutas doc 07 presentes, sin secretos." -ForegroundColor Green