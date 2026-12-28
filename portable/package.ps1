[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Runtime,
    [switch]$SmokeTest,
    [string]$Destination
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..").Path
if (!$Destination) {
    $Destination = Join-Path $root 'build\Ecomaxx'
}
$runtimeRoot = (Resolve-Path -LiteralPath $Runtime).Path
$bin = Join-Path $runtimeRoot 'mingw64\bin'
$octave = Join-Path $bin 'octave-gui.exe'
if (!(Test-Path -LiteralPath $octave -PathType Leaf)) {
    throw "Expected $octave. Select the extracted folder containing mingw64. Do not substitute octave-cli."
}
$plugin = Get-ChildItem -LiteralPath $runtimeRoot -Filter qwindows.dll -File -Recurse |
    Where-Object { $_.Directory.Name -eq 'platforms' } | Select-Object -First 1
if (!$plugin) {
    throw "Missing Qt platforms\qwindows.dll under $runtimeRoot. Extract the full Octave 9.4.0 archive."
}
$platforms = $plugin.Directory.FullName
$plugins = $plugin.Directory.Parent.FullName
$qtBin = Join-Path (Split-Path -Parent $plugins) 'bin'
if (!(Test-Path -LiteralPath $qtBin -PathType Container)) { $qtBin = $bin }
$dest = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if ($dest.StartsWith($runtimeRoot.TrimEnd('\') + '\',[StringComparison]::OrdinalIgnoreCase)) {
    throw 'Choose an output folder outside the Octave runtime.'
}
if (!$SmokeTest -and (Test-Path -LiteralPath $dest)) {
    throw "Choose a new -Destination. Existing files in $dest will be preserved."
}

# Check the actual Windows binary and Qt before copying the runtime.
$probe = [IO.Path]::GetTempFileName()
$previous = @{}
foreach ($name in 'ECOMAXX_PROBE','OCTAVE_HOME','OCTAVE_PATH','QT_PLUGIN_PATH','QT_QPA_PLATFORM_PLUGIN_PATH','PATH') {
    $previous[$name] = [Environment]::GetEnvironmentVariable($name)
}
$options = '--no-gui --quiet --no-history --norc --eval '
$check = "assert(strcmp(version(),'9.4.0')); graphics_toolkit('qt'); f=figure('visible','off'); uicontrol(f,'string','OK'); drawnow; delete(f); fid=fopen(getenv('ECOMAXX_PROBE'),'w'); fprintf(fid,'OK'); fclose(fid);"
try {
    $env:ECOMAXX_PROBE = $probe
    $env:OCTAVE_HOME = Split-Path $bin
    $env:OCTAVE_PATH = $null
    $env:QT_PLUGIN_PATH = $plugins
    $env:QT_QPA_PLATFORM_PLUGIN_PATH = $platforms
    $env:PATH = "$bin;$qtBin;$env:PATH"
    $p = Start-Process -FilePath $octave -WorkingDirectory $root -Wait -PassThru -ArgumentList ($options + '"' + $check + '"')
    if ($p.ExitCode -ne 0 -or (Get-Content -LiteralPath $probe -Raw) -ne 'OK') {
        throw 'Octave 9.4.0 Qt probe failed. Check the Windows archive, initialization and graphics support.'
    }
    if ($SmokeTest) {
        $p = Start-Process -FilePath $octave -WorkingDirectory $root -Wait -PassThru -ArgumentList ($options + '"graphics_toolkit(''qt''); ecomaxx_game();"')
        if ($p.ExitCode -ne 0) { throw "Octave exited with code $($p.ExitCode)." }
        return
    }
} finally {
    foreach ($name in $previous.Keys) {
        [Environment]::SetEnvironmentVariable($name,$previous[$name])
    }
    Remove-Item -LiteralPath $probe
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
# Store only runtime-relative paths so the launcher can reuse the probed layout.
$offset = $runtimeRoot.TrimEnd('\','/').Length + 1
@('[Qt]', "Plugins=$($plugins.Substring($offset))", "Bin=$($qtBin.Substring($offset))") |
    Set-Content -LiteralPath "$dest\qt.ini" -Encoding Unicode
New-Item -ItemType Directory -Path "$dest\licenses" | Out-Null
Copy-Item "$PSScriptRoot\NOTICE.txt" "$dest\licenses"
Write-Host "Test $launcher before distributing the entire Ecomaxx folder."
