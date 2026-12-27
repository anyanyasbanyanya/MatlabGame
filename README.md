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
