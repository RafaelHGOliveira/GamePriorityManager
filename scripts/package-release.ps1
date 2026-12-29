# Makes what a release publishes, in -Out: GPM-<version>.exe and release-notes.md, the text of the
# release with the size and SHA-256 of that exe. Creates no tag and no release.
# -Notes is the text to fill in, one of .github/release-notes/.
param(
    [Parameter(Mandatory)][string]$Version,
    [Parameter(Mandatory)][string]$Exe,
    [Parameter(Mandatory)][string]$Notes,
    [Parameter(Mandatory)][string]$Out,
    [string]$Repository = 'RafaelHGOliveira/GamePriorityManager'
)
$ErrorActionPreference = 'Stop'
$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
New-Item -ItemType Directory -Force $Out | Out-Null

$packaged = Join-Path $Out "GPM-$Version.exe"
Copy-Item -LiteralPath $Exe -Destination $packaged
$sha = (Get-FileHash -LiteralPath $packaged -Algorithm SHA256).Hash.ToLowerInvariant()
# Whole MB, as v1 always said, except for an exe so small that this would hide half of it.
$mb = (Get-Item -LiteralPath $packaged).Length / 1MB
$size = if ($mb -ge 10) { "$([math]::Floor($mb)) MB" } else { $mb.ToString('0.0', [cultureinfo]::InvariantCulture) + ' MB' }

$text = (Get-Content -LiteralPath $Notes -Raw -Encoding utf8).Replace("`r`n", "`n")
$values = @{ version = $Version; size = $size; sha256 = $sha; repository = $Repository }
foreach ($name in $values.Keys) { $text = $text.Replace("{$name}", $values[$name]) }
if ($text -match '\{\w+\}') { throw "$Notes has a placeholder this script does not fill: $($Matches[0])" }
Set-Content -LiteralPath (Join-Path $Out 'release-notes.md') -Value $text -NoNewline -Encoding utf8NoBOM

"$packaged, $size, SHA-256 $sha"
