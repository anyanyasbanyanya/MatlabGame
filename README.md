# Ecomaxx

Extract the entire ZIP. In desktop MATLAB, set Current Folder to the folder containing
`ecomaxx_game.m` and run `ecomaxx_game`. The game adds its own paths.

Use a graphical MATLAB installation with classic figures and dialogs,
`disableDefaultInteractivity`, `sgtitle` and PNG support. No minimum release
has been verified. No add-on toolbox or network service was identified in the
game code. Python is only for the optional independent engineering check.

## Play and demonstrate Day 1

Select **Start campaign → Play campaign → Day 1**. Move with WASD or the
arrow keys and press **E** beside an object. **T** shows responsibilities,
**L** the log and **P** the live footprint. **Esc** asks to leave the attempt.

1. Take a short shower. At the stove choose **Cook on stove → Scrambled eggs & bread**.
2. Leave through the door. Walk via the street crossing and confirm travel.
   Arrive by 09:00. On the static university overview press **E** and choose
   **Attend class → No laptop**.
3. Press **E → Have lunch**. Choose tomato pasta at the cafeteria counter.
   Use the exit, then **E → Return to apartment** and walk home.
4. Enter **Home** on the street. At the stove choose **Prepare without heat →
   Cheese & tomato sandwich**. Check **T**, then use the bed and confirm **End day**.
5. With just these choices expect 100/100, Gold and a star. Show the daily
   footprint, **Detailed results**, **Consumption guide** and **View charts**
   to compare the player with Eco, Typical and High. Close charts and select
   **Next Day**, **Replay Day** or **Campaign Menu**.

Each missing responsibility costs 15% of the original environmental score.
Passing requires all six responsibilities, the minimum score and the daily
target. After passing all seven days, open **Weekly Report** from the campaign
menu to see each day's best successful attempt and **View charts**.

For a short presentation, exit the game after the daily demo and run
`addpath('tests','engineering/models'); demo_weekly_report` from the root.
This uses **synthetic fixture history** with retries and replays, independent
of live progress. It does not unlock days.

**Start campaign → Enable developer mode** opens all seven days. On playable
maps F1 restores the normal view, F2 shows the grid, F3 collisions and F4
interactions. Switching modes retains separate progress in memory.
Exiting Ecomaxx discards both campaigns.

## Verify from the project root

Run in the MATLAB Command Window.

```matlab
addpath('locations','tests','engineering/models','engineering/tests');
files = [dir('tests/test_*.m'); dir('engineering/tests/test_*.m')];
assert(numel(files) == 17);
for k = 1:numel(files)
    [~, name] = fileparts(files(k).name);
    fprintf('\nRunning %s\n', name);
    feval(name);
end
disp('All 17 test entry points passed.');
```

For Code Analyzer and a runtime product inventory, run the following in MATLAB.

```matlab
sources = dir(fullfile(pwd,'**','*.m'));
for k = 1:numel(sources)
    file = fullfile(sources(k).folder,sources(k).name);
    fprintf('\n%s\n',file);
    checkcode(file,'-id')
end
[dependencies,products] = matlab.codetools.requiredFilesAndProducts('ecomaxx_game.m');
disp({products.Name})
```

Optional independent check from a terminal in a disposable copy of the root
with Python 3 installed: `python3 engineering/tests/check_reference.py`.
This regenerates three CSV files. Compare them with the originals.

## Windows standalone build

Use Windows 11 x64 with MATLAB R2025b and licensed MATLAB Compiler.
Open the project root in MATLAB and run the following in a fresh session.

```matlab
root = pwd;
results = build_ecomaxx();
exe = fullfile(root,'build','application','Ecomaxx.exe');
disp(exe)
winopen(fileparts(exe))
```

Double-click Ecomaxx.exe in Explorer. To check a different working directory,
open PowerShell in the executable folder and run

```powershell
$exe = (Resolve-Path .\Ecomaxx.exe).Path
Set-Location $env:TEMP
Start-Process -FilePath $exe -WorkingDirectory $env:TEMP
```

The build includes the four map images explicitly. Compiler resolves the
game, location, model and private function calls from the build paths.
Reference profiles are calculated in MATLAB. The CSVs are test data.

### Distribute with MATLAB Runtime

Keep the MATLAB build session open. Create the smaller online installer with

```matlab
compiler.package.installer(results,'InstallerName','EcomaxxSetup', ...
    'RuntimeDelivery','web','OutputDir',fullfile(root,'build','online'));
```

For offline installation, first download the Windows x64 MATLAB Runtime
R2025b installer on the build computer using `compiler.runtime.download`.
Keep the download intact. Then run

```matlab
compiler.package.installer(results,'InstallerName','EcomaxxOfflineSetup', ...
    'RuntimeDelivery','installer','OutputDir',fullfile(root,'build','offline'));
```

Copy the resulting installer from the selected output directory to a clean
Windows x64 computer without MATLAB. Run setup and allow it to install the
matching R2025b Runtime. The web installer needs internet during setup.
Test the offline installer with networking disabled on a fresh machine or VM
snapshot. Launch the installed game without the source tree or MATLAB license.

Check both modes, complete the Day 1 route above through all four maps,
inspect daily results and charts, and close and reopen the game. For the
weekly dashboard, pass all seven days in one session and open Weekly Report
and View charts. The MATLAB demonstration fixture is excluded from the build.

## Portable Windows build with GNU Octave

This option runs the same game sources using a bundled interpreter. The
native x64 Ecomaxx.exe launcher waits for the Qt process to exit. There is
no MATLAB Compiler step. The preparation kit alone is incomplete until
the Windows runtime is added.

### Check the Windows runtime first

1. From https://octave.org/download follow the Windows links to the
   [GNU archive](https://ftp.gnu.org/gnu/octave/windows/). Look for the
   **9.4.0 Windows x64 portable ZIP or 7z**. This pins the interpreter
   version tested on Linux. Windows Qt, fonts, packaging and graphics drivers
   still need verification. Use a clean extraction outside the project,
   for example `C:\Octave94`. Pass the folder directly containing
   `mingw64`. Keep all files, notices and subdirectories intact.
2. Follow the distribution README for any required first-run initialization.
   Use the included Octave desktop launcher for this manual test. In the
   command window, set the path below to the extracted project root.

```matlab
cd('C:\Ecomaxx Kit')
disp(version)
disp(available_graphics_toolkits())
graphics_toolkit('qt')
ecomaxx_game
```

3. Complete the Day 1 route above. Exit and optionally run the weekly
   demonstration in Octave. Then close Octave. From PowerShell in the
   project root run the direct-process smoke test below. Adjust the runtime
   path to your extraction.

```powershell
powershell.exe -NoProfile -File .\portable\package.ps1 -Runtime 'C:\Octave94' -SmokeTest
```

The script checks for `mingw64\bin\octave-gui.exe`, locates the runtime's
`platforms\qwindows.dll`, configures Octave and Qt for the child process,
tests version 9.4.0,
creates a Qt figure and control and checks that the process completed the
probe. The direct invocation uses `--no-gui --quiet --no-history --norc`
with `--eval "graphics_toolkit('qt'); ecomaxx_game();"`. This skips the
IDE while retaining Qt. These Windows paths and flags must pass the probe
and interactive test on the actual archive. If they fail, stop and record
the error and actual bin directory listing.

### Package after both smoke tests pass

The kit includes `portable\Ecomaxx.exe`. For a Git checkout without that file,
put x64 MinGW-w64 GCC on the build machine's PATH. The script will compile
the launcher. To rebuild it explicitly from source use

```powershell
gcc -Os -s -municode -mwindows -static '-Wl,--no-insert-timestamp' .\portable\launcher.c -o .\portable\Ecomaxx.exe
```

Run the following from the project root. Omitting `-Destination` uses
`build\Ecomaxx` under the project root. Use a new destination on each run.
Keep the generated `qt.ini` beside Ecomaxx.exe when copying the distribution.
It records the Qt directories relative to the bundled runtime.

```powershell
powershell.exe -NoProfile -File .\portable\package.ps1 -Runtime 'C:\Octave94' -Destination 'C:\Portable Test\Ecomaxx'
Set-Location $env:TEMP
Start-Process -FilePath 'C:\Portable Test\Ecomaxx\Ecomaxx.exe' -WorkingDirectory $env:TEMP -Wait
```

On a clean offline Windows x64 machine test the complete folder after moving
it to a different path with spaces. Double-click Ecomaxx.exe. Confirm both
modes, arrow keys and WASD, E/L/T/P/Esc, developer F1–F4, all four maps,
Day 1 results, charts, replay, Day 2 unlock and normal exit with no lingering
process. Check the weekly report after seven passes. The test fixture stays
outside the portable application. No compiler, MATLAB, Python or separately
installed Octave should be needed by players.

Keep paths short. A signed executable is not provided. Before redistribution
review `portable/NOTICE.txt`, retain all runtime licenses and provide the
corresponding source required by those licenses. Archive the whole tested
Ecomaxx folder, including its runtime, game and licenses directories.
