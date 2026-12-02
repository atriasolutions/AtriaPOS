# Genera docs/openapi/atria-pos-v0.yaml desde endpoints REST en doc 07 (DEC-037, SLICE-222).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$doc07 = Join-Path $root 'docs\07-contratos-api-publica.md'
$out = Join-Path $root 'docs\openapi\atria-pos-v0.yaml'

$text = Get-Content $doc07 -Raw -Encoding UTF8
$pattern = '(?m)^#{3,4} `(?<method>GET|POST|PUT|PATCH|DELETE) (?<path>/[^\s`?]+)'
$matches = [regex]::Matches($text, $pattern)

$ops = @{}
foreach ($m in $matches) {
    $method = $m.Groups['method'].Value.ToLower()
    $path = $m.Groups['path'].Value
  if ($path -match '/v1/charges') {
        $path = '/v1/charges'
    }
    if (-not $ops.ContainsKey($path)) {
        $ops[$path] = @{}
    }
    $ops[$path][$method] = $true
}

$sortedPaths = $ops.Keys | Sort-Object

$yaml = @"
openapi: 3.0.3
info:
  title: Atria POS API pública
  description: |
    Derivado de `docs/07-contratos-api-publica.md`. Fuente legible humana doc 07;
    este archivo es contrato machine-readable (DEC-037). API in-process en MVP.
  version: v0
  contact:
    name: Atria Solutions SpA
externalDocs:
  description: Contrato canónico (markdown)
  url: ../07-contratos-api-publica.md
servers:
  - url: http://127.0.0.1:8765
    description: Companion LAN embebido en pos_app (DEC-026)
  - url: in-process://core
    description: Servicios Dart in-process (MVP)
tags:
  - name: API-001
    description: Productos
  - name: API-002
    description: Carro y venta
  - name: API-003
    description: Turno y cierre
  - name: API-004
    description: Inventario
  - name: API-005
    description: Cola DTE
  - name: API-006
    description: Autenticación
  - name: API-007
    description: Tienda
  - name: API-008
    description: Reportes
  - name: API-009
    description: Auditoría
  - name: API-010
    description: Certificado fiscal
  - name: API-011
    description: Colaboradores
  - name: API-012
    description: Movimientos efectivo
  - name: API-013
    description: Export CSV
  - name: API-014
    description: Alertas stock
  - name: API-015
    description: Terminal y Transbank sandbox
  - name: Companion
    description: RF-098 LAN
paths:
"@

function Tag-ForPath([string]$path) {
    if ($path -match '/companion/|/c/\{|/companion') { return 'Companion' }
    if ($path -match '/carts|/sales|/credit-notes|/product-exchange') { return 'API-002' }
    if ($path -match '/shifts') { return 'API-003' }
    if ($path -match '/scan-sessions|/inventory|/adjustments|/stock-receipts|/stock') { return 'API-004' }
    if ($path -match 'dte-queue') { return 'API-005' }
    if ($path -match '/auth/') { return 'API-006' }
    if ($path -match '/stores/bootstrap|/stores/active|pos-template|operational-config') { return 'API-007' }
    if ($path -match '/reports/') { return 'API-008' }
    if ($path -match 'audit-trail') { return 'API-009' }
    if ($path -match 'fiscal/certificate') { return 'API-010' }
    if ($path -match 'collaborators') { return 'API-011' }
    if ($path -match 'cash-movements') { return 'API-012' }
    if ($path -match 'sales-export') { return 'API-013' }
    if ($path -match 'low-stock-alerts') { return 'API-014' }
    if ($path -match '/v1/charges') { return 'API-015' }
    return 'API-001'
}

foreach ($path in $sortedPaths) {
    $yaml += "`n  $path`:"
    $tag = Tag-ForPath $path
    $methods = $ops[$path].Keys | Sort-Object
    foreach ($method in $methods) {
        $opId = ($method + $path -replace '[/{}\-]', '_').Trim('_')
        $yaml += @"

    ${method}:
      tags: [$tag]
      operationId: $opId
      summary: Ver doc 07 — ``$($method.ToUpper()) $path``
      responses:
        '200':
          description: Respuesta exitosa (shape en doc 07)
        '201':
          description: Creado
        '400':
          description: VALIDACION
          content:
            application/json:
              schema:
                `$ref: '#/components/schemas/ApiError'
        '401':
          description: NO_AUTORIZADO
        '403':
          description: PROHIBIDO o TURNO_CERRADO
        '404':
          description: NO_ENCONTRADO
        '409':
          description: CONFLICTO
"@
    }
}

if ($ops.ContainsKey('/v0/stores/{storeId}/products/search')) {
    $yaml = $yaml -replace "(?ms)(  /v0/stores/\{storeId\}/products/search:\n    get:.*?responses:)", "`$1`n      parameters:`n        - name: q`n          in: query`n          schema:`n            type: string"
}

$yaml += @"

components:
  schemas:
    ApiError:
      type: object
      required: [error]
      properties:
        error:
          type: object
          required: [code, message]
          properties:
            code:
              type: string
              enum:
                - VALIDACION
                - NO_AUTORIZADO
                - NO_ENCONTRADO
                - CONFLICTO
                - DTE_NO_DISPONIBLE
                - TURNO_CERRADO
            message:
              type: string
            details:
              type: object
              additionalProperties: true
"@

$dir = Split-Path $out
if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir | Out-Null
}
[System.IO.File]::WriteAllText($out, $yaml.TrimEnd() + "`n", [System.Text.UTF8Encoding]::new($false))
Write-Host "Wrote $($ops.Count) paths to $out"