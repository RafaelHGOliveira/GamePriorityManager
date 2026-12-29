# Builds the Blood app (blood/) to publish/blood/gpm.exe, or to -Out.
# With -Probe, builds the probe (blood-probe/) to publish/blood/gpm-probe.exe instead.
# Always for plain x86-64: Blood's default needs AVX2, which the port must not (ADR 0005 spec).
# Needs `blood` 0.0.26 on PATH and Clang 16+ (BLOOD_CC, or clang on PATH); setup-blood.ps1 gets both.
param([switch]$Probe, [string]$Out)
$ErrorActionPreference = 'Stop'
$dir, $entry, $exe = if ($Probe) { 'blood-probe', 'probe.main', 'gpm-probe.exe' } else { 'blood', 'gpm.main', 'gpm.exe' }
if (-not $Out) { $Out = "$PSScriptRoot\..\publish\blood\$exe" }
$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
$env:BLOOD_CPU = 'x86-64'
Push-Location "$PSScriptRoot\..\$dir"
try {
    blood build $entry -o $Out
    if ($LASTEXITCODE) { throw "blood build failed ($LASTEXITCODE)" }
} finally { Pop-Location }
