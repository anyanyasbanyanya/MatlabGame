[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Runtime,
    [switch]$SmokeTest,
    [string]$Destination = (Join-Path $PSScriptRoot '..\build\Ecomaxx')
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..").Path
$runtimeRoot = (Resolve-Path -LiteralPath $Runtime).Path
$bin = Join-Path $runtimeRoot 'mingw64\bin'
$octave = Join-Path $bin 'octave-gui.exe'
if (!(Test-Path -LiteralPath $octave -PathType Leaf)) {
    throw "Expected $octave. Select the extracted folder containing mingw64. Do not substitute octave-cli."
}
$dest = [IO.Path]::GetFullPath($Destination)
if ($dest.StartsWith($runtimeRoot.TrimEnd('\') + '\',[StringComparison]::OrdinalIgnoreCase)) {
    throw 'Choose an output folder outside the Octave runtime.'
}
if (!$SmokeTest -and (Test-Path -LiteralPath $dest)) {
    throw "Choose a new -Destination. Existing files in $dest will be preserved."
}

# Check the actual Windows binary and Qt before copying the runtime.
$probe = [IO.Path]::GetTempFileName()
$env:ECOMAXX_PROBE = $probe
$env:OCTAVE_HOME = Split-Path $bin
$env:OCTAVE_PATH = $null
$env:QT_PLUGIN_PATH = $null
$env:QT_QPA_PLATFORM_PLUGIN_PATH = $null
$options = '--no-gui --quiet --no-history --norc --eval '
$check = "assert(strcmp(version(),'9.4.0')); graphics_toolkit('qt'); f=figure('visible','off'); uicontrol(f,'string','OK'); drawnow; delete(f); fid=fopen(getenv('ECOMAXX_PROBE'),'w'); fprintf(fid,'OK'); fclose(fid);"
try {
    $p = Start-Process -FilePath $octave -WorkingDirectory $root -Wait -PassThru -ArgumentList ($options + '"' + $check + '"')
    if ($p.ExitCode -ne 0 -or (Get-Content -LiteralPath $probe -Raw) -ne 'OK') {
        throw 'Octave 9.4.0 Qt probe failed. Check the Windows archive, initialization and graphics support.'
    }
} finally {
    Remove-Item -LiteralPath $probe
    $env:ECOMAXX_PROBE = $null
}
if ($SmokeTest) {
    $p = Start-Process -FilePath $octave -WorkingDirectory $root -Wait -PassThru -ArgumentList ($options + '"graphics_toolkit(''qt''); ecomaxx_game();"')
    if ($p.ExitCode -ne 0) { throw "Octave exited with code $($p.ExitCode)." }
    return
}

$game = Join-Path $dest 'game'
New-Item -ItemType Directory -Path $game -Force | Out-Null
$launcher = Join-Path $dest 'Ecomaxx.exe'
if (Test-Path "$PSScriptRoot\Ecomaxx.exe") {
    Copy-Item "$PSScriptRoot\Ecomaxx.exe" $launcher
} else {
    & gcc -Os -s -municode -mwindows -static '-Wl,--no-insert-timestamp' "$PSScriptRoot\launcher.c" -o $launcher
    if ($LASTEXITCODE -ne 0) { throw 'Launcher compilation failed. Use x64 MinGW-w64 GCC.' }
}
Copy-Item "$root\ecomaxx_*.m" $game
foreach ($dir in 'private','locations','engineering\models','engineering\models\private','assets\maps') {
    $target = Join-Path $game $dir
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    $pattern = if ($dir -eq 'assets\maps') { '*.png' } else { '*.m' }
    Copy-Item "$root\$dir\$pattern" $target
}
foreach ($map in 'apartmentPXL','street','universityOverview','university') {
    if (!(Test-Path "$game\assets\maps\$map.png")) { throw "Missing $map.png" }
}
Copy-Item -LiteralPath $runtimeRoot -Destination "$dest\runtime" -Recurse -Force
New-Item -ItemType Directory -Path "$dest\licenses" | Out-Null
Copy-Item "$PSScriptRoot\NOTICE.txt" "$dest\licenses"
Write-Host "Test $launcher before distributing the entire Ecomaxx folder."
