<#
.SYNOPSIS
Works around spago's `spawn EINVAL` on Windows by replacing the npm `purs` shims
in node_modules/.bin with a real `purs.exe`.

.DESCRIPTION
spago's vendored cross-spawn port (Node.Library.Execa.CrossSpawn) looks up the
search path with a case-sensitive `lookup "Path"`, where upstream cross-spawn
uses the `path-key` package to find the key case-insensitively. Windows spells
the variable `Path`; bash spells it `PATH`, and so does every process bash
launches.

That lookup is what rewrites a `.cmd` target into `cmd.exe /d /s /c ...`. When it
misses, spago raw-spawns the literal string "purs.cmd" with `shell: false`, which
Node >= 18.20.2 refuses (CVE-2024-27980) - hence EINVAL in git bash and anything
started from it, but not in a native PowerShell or cmd session.

Hiding every extension-bearing `purs` shim makes spago's probe fall through to its
bare-`purs` fallback, which lands on the purs.exe this script creates:

  - PATH-cased env (git bash): the path lookup misses, so libuv resolves the bare
    name against its hardcoded .com/.exe/.bat/.cmd list and finds purs.exe.
  - Path-cased env (PowerShell): the lookup hits, and .exe is spawned directly
    with no cmd.exe wrapper.

The extensionless `purs` shim must be hidden too. With a Path-cased env, the
resolver's first pass searches with no extension list at all, finds that sh
script, reads its `#!/bin/sh` shebang and tries to spawn `/bin/sh` - which fails
on Windows. Nothing in package.json calls `purs` directly, so hiding it is safe.

Re-run after any `npm install` / `npm ci`, which restores the npm shims and can
swap in a new purs.bin. The re-run always rebuilds purs.exe, so a compiler version
bump is picked up.

.PARAMETER Revert
Undo the patch: restore the original shims and delete purs.exe.

.EXAMPLE
./fix-purs-shim.ps1
./fix-purs-shim.ps1 -Revert
#>
[CmdletBinding()]
param(
  [switch] $Revert
)

$ErrorActionPreference = 'Stop'

$binDir = Join-Path $PSScriptRoot 'node_modules\.bin'
$pursBin = Join-Path $PSScriptRoot 'node_modules\purescript\purs.bin'
$pursExe = Join-Path $binDir 'purs.exe'
# All three can be resolved ahead of purs.exe, depending on the env's PATH-key casing.
$shims = @('purs.cmd', 'purs.ps1', 'purs')

if (-not (Test-Path $binDir)) {
  throw "Not found: $binDir. Run npm install first."
}

if ($Revert) {
  foreach ($shim in $shims) {
    $backup = Join-Path $binDir "$shim.orig"
    if (Test-Path $backup) {
      Move-Item -Path $backup -Destination (Join-Path $binDir $shim) -Force
      Write-Host "restored $shim"
    }
  }
  if (Test-Path $pursExe) {
    Remove-Item $pursExe -Force
    Write-Host "removed purs.exe"
  }
  Write-Host 'Reverted.' -ForegroundColor Yellow
  return
}

if (-not (Test-Path $pursBin)) {
  throw "Not found: $pursBin. Run npm install first."
}

# Always recreate rather than skipping when purs.exe is already there. npm replaces
# purs.bin on a version bump (unlink + create) instead of writing it in place, which
# severs the hardlink, so a leftover purs.exe still holds the previous compiler.
if (Test-Path $pursExe) {
  Remove-Item $pursExe -Force
}

# A hardlink costs no disk; it needs both paths on one volume, which node_modules
# guarantees.
try {
  New-Item -ItemType HardLink -Path $pursExe -Target $pursBin | Out-Null
  Write-Host "created purs.exe (hardlink -> purs.bin)"
}
catch {
  Copy-Item -Path $pursBin -Destination $pursExe -Force
  Write-Host "created purs.exe (copy -> purs.bin; hardlink failed: $($_.Exception.Message))"
}

# Smoke-test before hiding anything: a failure here (bad hardlink, AV quarantine,
# arch mismatch) then leaves the working npm shims in place instead of stranding
# node_modules/.bin with no usable purs at all.
$version = & $pursExe --version
if ($LASTEXITCODE -ne 0) {
  throw "purs.exe --version failed with exit code $LASTEXITCODE"
}

foreach ($shim in $shims) {
  $path = Join-Path $binDir $shim
  if (Test-Path $path) {
    Move-Item -Path $path -Destination "$path.orig" -Force
    Write-Host "hid $shim (-> $shim.orig)"
  }
}

Write-Host ''
Write-Host "Patched. purs $version is now reachable as purs.exe." -ForegroundColor Green
Write-Host 'Verify with: npx spago build'
