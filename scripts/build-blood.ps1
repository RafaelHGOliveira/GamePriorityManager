# Builds the Blood app (blood/) to publish/blood/gpm.exe, or to -Out.
# Always for plain x86-64: Blood's default needs AVX2, which the port must not (ADR 0005 spec).
# Needs `blood` 0.0.26 on PATH and Clang 16+ (BLOOD_CC, or clang on PATH); setup-blood.ps1 gets both.
param([string]$Out = "$PSScriptRoot\..\publish\blood\gpm.exe")
$ErrorActionPreference = 'Stop'
$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
$env:BLOOD_CPU = 'x86-64'
Push-Location "$PSScriptRoot\..\blood"
try {
    blood build gpm.main -o $Out
    if ($LASTEXITCODE) { throw "blood build failed ($LASTEXITCODE)" }
} finally { Pop-Location }
