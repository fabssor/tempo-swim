# Builds the server (tempo_server.exe) and the Windows client, and packages them.
# Run in PowerShell on Windows (not WSL), from a "x64 Native Tools" / Developer shell
# or with Visual Studio 2022 (C++ workload), CMake, Ninja, git and Flutter on PATH.
#
#   scripts\build.ps1                 Release build of server and client -> dist\windows\
#   scripts\build.ps1 -What server    only the server (server\build-win\tempo_server.exe)
#   scripts\build.ps1 -Vcpkg C:\vcpkg use this vcpkg (default: $env:VCPKG_ROOT, else cloned to .vcpkg)
#   scripts\build.ps1 -NoTests        do not build tempo_tests (release builds)
#
# Result: dist\windows\ with TEMPO.exe, its DLLs and data\ and tempo_server.exe in the
# same folder (the client looks for the server next to itself).
param(
  [ValidateSet('all', 'server', 'client')][string]$What = 'all',
  [string]$Vcpkg = $env:VCPKG_ROOT,
  [switch]$NoTests
)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot

function Step($text) { Write-Host "`n==> $text" -ForegroundColor Blue }
function Run($exe, [string[]]$arguments) {
  & $exe @arguments
  if ($LASTEXITCODE -ne 0) { throw "$exe failed ($LASTEXITCODE)" }
}

if ($What -ne 'client') {
  if (-not $Vcpkg) {
    $Vcpkg = Join-Path $Root '.vcpkg'
    if (-not (Test-Path $Vcpkg)) {
      Step 'Cloning vcpkg'
      Run git @('clone', '--depth', '1', 'https://github.com/microsoft/vcpkg.git', $Vcpkg)
      Run (Join-Path $Vcpkg 'bootstrap-vcpkg.bat') @('-disableMetrics')
    }
  }
  $triplet = 'x64-windows-static'
  Step 'Installing server dependencies with vcpkg (first time: ~15 min)'
  Run (Join-Path $Vcpkg 'vcpkg.exe') @('install', '--triplet', $triplet,
    'protobuf', 'sqlite3', 'jsoncpp', 'zlib', 'openssl')

  $build = Join-Path $Root 'server\build-win'
  Step 'Building server (Release)'
  $testFlag = if ($NoTests) { '-DTEMPO_BUILD_TESTS=OFF' } else { '-DTEMPO_BUILD_TESTS=ON' }
  Run cmake @('-S', (Join-Path $Root 'server'), '-B', $build, '-G', 'Ninja',
    '-DCMAKE_BUILD_TYPE=Release', $testFlag,
    "-DCMAKE_TOOLCHAIN_FILE=$Vcpkg\scripts\buildsystems\vcpkg.cmake",
    "-DVCPKG_TARGET_TRIPLET=$triplet",
    '-DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded')
  Run cmake @('--build', $build)
  if (-not (Test-Path (Join-Path $build 'tempo_server.exe'))) { throw 'tempo_server.exe was not built' }
}

if ($What -ne 'server') {
  Step 'Building client (windows, release)'
  Push-Location (Join-Path $Root 'client')
  try {
    Run flutter @('pub', 'get')
    Run flutter @('build', 'windows', '--release')
  } finally { Pop-Location }
}

if ($What -eq 'all') {
  Step 'Packaging dist\windows'
  $dist = Join-Path $Root 'dist\windows'
  if (Test-Path $dist) { Remove-Item -Recurse -Force $dist }
  New-Item -ItemType Directory -Path $dist | Out-Null
  Copy-Item -Recurse (Join-Path $Root 'client\build\windows\x64\runner\Release\*') $dist
  Copy-Item (Join-Path $Root 'server\build-win\tempo_server.exe') $dist
  Write-Host "Done: $dist"
}
