# Makes what a release publishes, in -Out: GPM.exe and release-notes.md, the text of the release with
# the size and SHA-256 of that exe. Creates no tag and no release.
# The name is the same in every release, capitals included: installed copies look for it to update.
# -Notes is the text to fill in: .github/release-notes/blood.md.
param(
    [Parameter(Mandatory)][string]$Version,
    [Parameter(Mandatory)][string]$Exe,
    [Parameter(Mandatory)][string]$Notes,
    [Parameter(Mandatory)][string]$Out,
    [string]$Repository = 'Rafaelh9siX/GamePriorityManager'
)
$ErrorActionPreference = 'Stop'

# GPM compares this with the latest release: an exe with a lower version would offer itself as an update for ever.
$built = (Get-Item -LiteralPath $Exe).VersionInfo.FileVersionRaw
if ("v$($built.Major).$($built.Minor).$($built.Build)" -ne ($Version -replace '-.*$')) {
    throw "$Exe is version $built, not ${Version}: change version in blood/package.blood"
}
$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
New-Item -ItemType Directory -Force $Out | Out-Null

$packaged = Join-Path $Out 'GPM.exe'
Copy-Item -LiteralPath $Exe -Destination $packaged
$sha = (Get-FileHash -LiteralPath $packaged -Algorithm SHA256).Hash.ToLowerInvariant()
$size = ((Get-Item -LiteralPath $packaged).Length / 1MB).ToString('0.0', [cultureinfo]::InvariantCulture) + ' MB'

$text = (Get-Content -LiteralPath $Notes -Raw -Encoding utf8).Replace("`r`n", "`n")
$values = @{ version = $Version; size = $size; sha256 = $sha; repository = $Repository }
foreach ($name in $values.Keys) { $text = $text.Replace("{$name}", $values[$name]) }
if ($text -match '\{\w+\}') { throw "$Notes has a placeholder this script does not fill: $($Matches[0])" }
Set-Content -LiteralPath (Join-Path $Out 'release-notes.md') -Value $text -NoNewline -Encoding utf8NoBOM

"$packaged, $size, SHA-256 $sha"
