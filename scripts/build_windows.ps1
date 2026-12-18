# Windows: flutter build windows + Inno Setup -> dist\portfly-setup-<versiya>.exe, Portfly-<versiya>-windows-portable.zip
#
#   pwsh ./scripts/build_windows.ps1        (yoki: powershell -ExecutionPolicy Bypass -File scripts\build_windows.ps1)
#
# Ixtiyoriy env: API_URL, APPCAST_URL (ilovaga), SKIP_ICONS=1, ISCC=<ISCC.exe yo'li>,
#   WINDOWS_CERT_PFX_BASE64 + WINDOWS_CERT_PASSWORD — exe va installerni imzolash (signtool)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root
$Dist = Join-Path $Root 'dist'
New-Item -ItemType Directory -Force -Path $Dist | Out-Null

function Log($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Find-Command([string]$name) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}
function Invoke-Checked([string]$exe, [string[]]$arguments) {
    & $exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "$exe xato bilan tugadi ($LASTEXITCODE)" }
}

# --- Versiya (yagona manba: pubspec.yaml) ---------------------------------------------------
$line = Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*([^\s#]+)' | Select-Object -First 1
if (-not $line) { throw 'pubspec.yaml da version topilmadi' }
$full = $line.Matches[0].Groups[1].Value
$parts = $full.Split('+')
$Version = $parts[0]
$Build = if ($parts.Length -gt 1) { $parts[1] } else { '0' }
Log "Portfly $Version (build $Build)"

# --- Ikonkalar (assets/icon/icon.png) -------------------------------------------------------
if ($env:SKIP_ICONS -ne '1') {
    Log 'Ikonkalar'
    $python = if ($env:PYTHON) { $env:PYTHON } else { 'python' }
    Invoke-Checked $python @('tool/gen_app_icons.py')
    Invoke-Checked 'dart' @('run', 'flutter_launcher_icons')
}

# --- Flutter build --------------------------------------------------------------------------
$defines = @()
foreach ($key in 'API_URL', 'APPCAST_URL') {
    $value = [Environment]::GetEnvironmentVariable($key)
    if ($value) { $defines += "--dart-define=$key=$value" }
}
Log 'flutter build windows'
Invoke-Checked 'flutter' @('pub', 'get')
Invoke-Checked 'flutter' (@('build', 'windows', '--release') + $defines)
$Release = Join-Path $Root 'build\windows\x64\runner\Release'
if (-not (Test-Path (Join-Path $Release 'portfly.exe'))) { throw "Build topilmadi: $Release" }

# --- Terminal buyrug'i (cli\) — {app}\bin\portfly.exe, PATH'ga installer qo'shadi --------------
Log 'portfly CLI'
$cliDefines = @("-DAPP_VERSION=$Version")
if ($env:API_URL) { $cliDefines += "-DAPI_URL=$($env:API_URL)" }
$Cli = Join-Path $Release 'bin\portfly.exe'
New-Item -ItemType Directory -Force -Path (Split-Path $Cli) | Out-Null
Push-Location (Join-Path $Root 'cli')
try {
    Invoke-Checked 'dart' @('pub', 'get')
    Invoke-Checked 'dart' (@('compile', 'exe', 'bin\portfly.dart', '-o', $Cli) + $cliDefines)
} finally {
    Pop-Location
}

# --- Imzolash (ixtiyoriy) -------------------------------------------------------------------
$pfx = $null
if ($env:WINDOWS_CERT_PFX_BASE64) {
    $pfx = Join-Path $env:TEMP 'portfly-codesign.pfx'
    [IO.File]::WriteAllBytes($pfx, [Convert]::FromBase64String($env:WINDOWS_CERT_PFX_BASE64))
}
function Sign-File([string]$file) {
    if (-not $pfx) { return }
    $signtool = Find-Command 'signtool.exe'
    if (-not $signtool) {
        $signtool = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\signtool.exe" | Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
    }
    Invoke-Checked $signtool @('sign', '/f', $pfx, '/p', $env:WINDOWS_CERT_PASSWORD, '/fd', 'sha256', '/tr', 'http://timestamp.digicert.com', '/td', 'sha256', $file)
}
Sign-File (Join-Path $Release 'portfly.exe')
Sign-File $Cli

# --- Portable (o'rnatishsiz) ------------------------------------------------------------------
Log 'Portable'
$stage = Join-Path $Root 'build\installers\windows\Portfly'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force -Path $stage | Out-Null
Copy-Item (Join-Path $Release '*') $stage -Recurse
$portable = Join-Path $Dist "Portfly-$Version-windows-portable.zip"
Compress-Archive -Path $stage -DestinationPath $portable -Force

# --- Inno Setup -----------------------------------------------------------------------------
$iscc = $env:ISCC
if (-not $iscc) { $iscc = Find-Command 'iscc.exe' }
if (-not $iscc) {
    $iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe", "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $iscc) { throw 'Inno Setup 6 topilmadi: https://jrsoftware.org/isdl.php (yoki choco install innosetup)' }

Log 'Inno Setup'
Invoke-Checked $iscc @(
    "/DAppVersion=$Version",
    "/DAppBuild=$Build",
    "/DSourceDir=$Release",
    "/DOutputDir=$Dist",
    "/DRepoDir=$Root",
    (Join-Path $Root 'installers\windows\portfly.iss')
)
$setup = Join-Path $Dist "portfly-setup-$Version.exe"
Sign-File $setup
if ($pfx) { Remove-Item $pfx -Force }

Log "Tayyor: $setup, $portable"
