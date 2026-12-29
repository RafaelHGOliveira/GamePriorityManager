# Unpacks the pinned Blood compiler and the LLVM it compiles and links with into -Dir, without
# installing anything. In GitHub Actions the next steps get `blood` on PATH and BLOOD_CC.
# Needs PowerShell 7.4+, `zstd` on PATH, and what LLVM does not bring: the MSVC libraries and the
# Windows SDK (Visual Studio). GitHub's Windows runners have them all.
# An archive already in -Dir is not downloaded again, but is always verified.
# To move to another version, change its url and sha256 together (GitHub shows the digest of each
# release file) and the version checked at the end.
param([Parameter(Mandatory)][string]$Dir)
$ErrorActionPreference = 'Stop'
$Dir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Dir)
$tar = "$env:SystemRoot\System32\tar.exe" # by full path: Git's tar cannot read a zip

function Get-Pinned([string]$Url, [string]$Sha256) {
    $archive = Join-Path $Dir ([uri]::UnescapeDataString(($Url -split '/')[-1]))
    if (-not (Test-Path -LiteralPath $archive)) {
        curl.exe -fsSL --retry 3 -o $archive $Url
        if ($LASTEXITCODE) { throw "Download failed ($LASTEXITCODE): $Url" }
    }
    $actual = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash
    if ($actual -ne $Sha256) { throw "SHA-256 mismatch for ${archive}: expected $Sha256, got $actual" }
    $archive
}

New-Item -ItemType Directory -Force "$Dir\blood", "$Dir\llvm" | Out-Null

$archive = Get-Pinned `
    -Url 'https://github.com/anomalyco/blood/releases/download/v0.0.26/blood-0.0.26-windows-x86_64.zip' `
    -Sha256 '99ce754484151e748bb0a02d67c5e2889c25ba56f1b1a805a28bc4d96d3f3cbb'
& $tar -xf $archive -C "$Dir\blood"
if ($LASTEXITCODE) { throw "Could not unpack $archive ($LASTEXITCODE)" }

$archive = Get-Pinned `
    -Url 'https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.7/clang%2Bllvm-23.1.7-x86_64-pc-windows-msvc.tar.zst' `
    -Sha256 '525654af41500b4ead89a02f1657d23fc1351ffb3950a936155fd19bf77c5322'
# Through zstd: Windows' tar refuses this archive ("Frame requires too much memory").
# Only what Blood uses: the whole archive is several GB unpacked.
zstd -d --long=31 -c $archive | & $tar -xf - -C "$Dir\llvm" --strip-components=1 `
    '*/bin/clang.exe' '*/bin/lld-link.exe' '*/bin/LLVM-C.dll' '*/lib/clang/*'
if ($LASTEXITCODE) { throw "Could not unpack $archive ($LASTEXITCODE)" }

$bloodBin = "$Dir\blood\bin"
$clang = "$Dir\llvm\bin\clang.exe"
$versions = @(& "$bloodBin\blood.exe" --version; & $clang --version; & "$Dir\llvm\bin\lld-link.exe" --version)
$versions
if (-not ($versions -match '^blood 0\.0\.26 ')) { throw 'The unpacked Blood is not 0.0.26' }
if (-not ($versions -match '^clang version 23\.1\.7 ')) { throw 'The unpacked Clang is not 23.1.7' }
if (-not ($versions -match '^LLD 23\.1\.7')) { throw 'The unpacked lld-link is not 23.1.7' }

if ($env:GITHUB_ACTIONS) {
    $bloodBin >> $env:GITHUB_PATH
    "BLOOD_CC=$clang" >> $env:GITHUB_ENV
} else {
    "`$env:PATH = '$bloodBin;' + `$env:PATH; `$env:BLOOD_CC = '$clang'"
}
