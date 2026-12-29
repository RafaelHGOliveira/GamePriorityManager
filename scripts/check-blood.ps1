# Type-checks and lints the Blood app and the probe, and fails on the first finding. Takes seconds.
# CI and .githooks/pre-commit run it. The lint finding turned off in blood/blood-lint.json,
# `unwired_export`, is about functions that only the tests call, such as the ids of buttons.
# Needs `blood` on PATH or where its installer puts it. With -IfInstalled, a PC without it passes.
param([switch]$IfInstalled)
$ErrorActionPreference = 'Stop'
$blood = (Get-Command blood -ErrorAction SilentlyContinue)?.Source ?? "$env:LOCALAPPDATA\Programs\Blood\bin\blood.exe"
if (-not (Test-Path -LiteralPath $blood)) {
    if ($IfInstalled) { 'Blood is not installed here: not checked, CI will.'; exit 0 }
    throw 'blood is not on PATH: see scripts/setup-blood.ps1'
}
foreach ($dir in 'blood', 'blood-probe') {
    Push-Location "$PSScriptRoot\..\$dir"
    try {
        & $blood --all-errors check
        if ($LASTEXITCODE) { Write-Host "$dir does not compile"; exit 1 }
        & $blood lint
        if ($LASTEXITCODE) { Write-Host "$dir has lint findings"; exit 1 }
    } finally { Pop-Location }
}
