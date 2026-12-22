$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$godot = Join-Path $PSScriptRoot 'Godot_v4.5.1-stable_win64_console.exe'
if (!(Test-Path -LiteralPath $godot)) { $godot = (Get-Command godot).Source }
function Invoke-GameBuildStep {
    & $godot --headless --path (Join-Path $root 'game') @args
    if ($LASTEXITCODE -ne 0) { throw "Godot devolvio $LASTEXITCODE" }
}
New-Item -ItemType Directory -Path (Join-Path $root 'build') -Force | Out-Null
# Evita que el editor 4.5.1 se cierre mientras termina la primera importacion.
Invoke-GameBuildStep --import --frame-delay 1000
Invoke-GameBuildStep --script res://tests/suite.gd
Invoke-GameBuildStep --script res://tests/low.gd
Invoke-GameBuildStep --script res://tests/tech.gd
Invoke-GameBuildStep --script res://tests/ari.gd
Invoke-GameBuildStep --script res://tests/nahu.gd
Invoke-GameBuildStep --script res://tests/input.gd
Invoke-GameBuildStep --script res://tests/matches.gd
Invoke-GameBuildStep --export-release Windows
Copy-Item (Join-Path $root 'game/fonts/OFL.txt') (Join-Path $root 'build/Barlow-OFL.txt')
Copy-Item (Join-Path $root 'licencias/*.txt') (Join-Path $root 'build')
Copy-Item (Join-Path $root 'JUGAR.txt') (Join-Path $root 'build')
