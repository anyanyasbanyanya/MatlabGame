# Apartment map

The game displays the complete [apartment artwork](assets/maps/apartmentPXL.png) on axes shared with the player. Its 1920 × 1440 pixels cover **32 columns × 24 rows**. Each of the four matrices is 24 × 32 (768 cells). For one-based cell (row, col), the corresponding one-based pixel rows are (row − 1) × 60 + 1 through row × 60, and likewise for columns. The top-left cell has its center at (0.5, 0.5) in game axes. Equal axis units preserve the aspect ratio when resizing. The player occupies [col − 1, row − 1, 1, 1].

## Map and interaction IDs

The numeric namespaces are independent. Their source is [ecomaxx_ids.m](ecomaxx_ids.m). Append new IDs to preserve existing values.

| Layer | Stable values |
| --- | --- |
| floorMap | 0 outside, 1 wood, 2 bathroom tile, 3 carpet, 4 threshold |
| objectMap | 0 empty, 1 wall, 2 bed, 3 sofa, 4 table, 5 fridge, 6 stove, 7 sink, 8 bathtub/shower, 9 washer, 10 TV/stand, 11 lamp (reserved), 12 computer desk, 13 toilet, 14 microwave, 15 oven, 16 entrance, 17 chair, 18 counter |
| collisionMap | Logical true blocks movement. Outside space, walls and solid objects block. An entrance object marks a walkable threshold. |
| interactionMap | 0 none, 1 fridge, 2 stove, 3 bathroom sink, 4 bathtub/shower, 5 washer, 6 TV, 7 lamp (reserved), 8 bed, 9 computer, 10 toilet, 11 microwave, 12 oven, 13 entrance, 14 kitchen sink |

## Walkthrough and alignment

The bedroom spawn is (8, 9), on open floor between the armchair and desk. Walk east through (9, 15) into the corridor. The bathroom entrance is above the corridor at (7, 17). The corridor opens south into the living room through row 10, columns 17–18. The east entrance threshold at (22, 30) is accessible from its west side. The adjacent exterior cell is blocked.

Collision uses whole cells and generally rounds solid footprints outward. Door leaves and thresholds are passable. The painted crest of the living-room sofa projects into the bottom 15 pixels of the lane above it. The renderer keeps that detail in front of the player using a static transparency mask on the original image. Object footprints include supporting furniture such as the computer desk and TV stand. Interaction IDs mark object cells with a reachable four-directional approach.

The bathroom's lower-right fixture is provisionally the washer. The cooktop and the dark oven front beneath it have separate targets within the same kitchen unit. The vertical bathroom fitting on the left is treated as the bathroom sink. SE1 should confirm these interpretations and the entrance footprint against the art. The lighting allocation is one bedroom LED, one bathroom LED and two living-room LEDs. They have no floor obstacles or active controls.

## Movement and interactions

Move one tile with WASD or the arrow keys. Press **E** to interact on the current tile or one tile up, down, left or right. Letter keys require a compatible keyboard layout. With a Russian layout, use arrows for movement and switch to English for E, L, T and P.

With no targets, E does nothing. A single target opens directly. For several targets, select one by name. Choose a duration and press OK to confirm, or cancel either list to leave without confirming. The shower offers 5, 10 and 20 minutes. Microwave warming offers 1, 3 and 5 minutes. Television and Computer each offer 30, 60 and 120 minutes. At (13, 24), use the stove to cook, prepare a cold sandwich or make a drink. At (13, 25), use the oven for baked potato and cheese. Breakfast and dinner follow the [daily routine](DAILY_ROUTINE.md). Each accepted choice advances the HUD clock once, records one row and returns control to the game. Moving around the map, waiting, cancellations, inactive objects and developer views leave the clock and log unchanged.

Press **L** for a read-only activity log. The latest footprint appears below the table. Select an earlier row to see its electricity, direct water, lifecycle water and total carbon. Close the log to resume play. The game locks input during dialogs. Press **T** for responsibilities during play.

### Module interfaces

- `ecomaxx_nearby_interactions(interactionMap, row, col)` returns a row vector of unique nonzero IDs in the search order above, skipping out-of-bounds cells.
- `ecomaxx_activity(id)` returns the interaction ID, display name, option labels and corresponding minutes in `id`, `name`, `options` and `minutes`. The interaction dispatcher supplies the meal choices for the stove and oven.
- `ecomaxx_activity_result(activity, choice)` converts a one-based option index to a struct with `activityId` (the interaction ID), `option` (label), `durationMinutes` and `confirmed`. An empty choice leaves the label and duration empty and confirmation false.
- `[result, finish] = ecomaxx_interact(nearby, state)` handles the MATLAB dialogs. The second output flags bed confirmation. The first returns `[]` for the bed or if no object was selected, an unconfirmed struct for a placeholder or canceled duration, and a confirmed struct on acceptance. Only consume results when `~isempty(result) && result.confirmed`.

### Simulated clock and activity log

- `ecomaxx_game_state()` starts day 1 at 07:00 (420 minutes). Pass an integer from 0 to 1439 to override the start, for example `ecomaxx_game_state(1439)` for 23:59. The game uses `state.currentLocation` to select the apartment map and spawn. Player coordinates remain in `playerState`.
- `state = ecomaxx_process_activity(state, result)` accepts the result of `ecomaxx_interact`. Empty or unconfirmed results return unchanged state. A confirmed duration must be a finite positive whole number of minutes. Invalid durations raise an error before any update. For an available option within the daily boundary the processor uses the supplied duration and appends one entry to `state.activityLog`.
- `ecomaxx_format_time(state.timeMinutes)` formats integer minutes since the initial midnight as HH:MM. Hours continue past 23 so a five-minute activity at 23:59 ends at 24:04. The campaign sets `state.day` to the selected day. The full log remains available until you leave the attempt, and finished attempts stay in memory until you exit the main menu. See the [campaign guide](CAMPAIGN.md).
- `ecomaxx_show_log(state)` displays a snapshot in MATLAB and resolves names through `ecomaxx_resolve_activity`. The caller holds the input lock. State initialization, processing and formatting also work in GNU Octave without graphics.

### Proposed SE2 interface

Each element of the ordered `state.activityLog` struct array represents one completed activity.

| Field | Meaning or proposed unit |
| --- | --- |
| `activityId` | Apartment interaction ID or negative ID from `ecomaxx_daily_config` |
| `option` | Selected option label |
| `location` | Location key at confirmation |
| `startMinutes`, `endMinutes` | Integer minutes from the initial midnight |
| `durationMinutes` | Elapsed minutes |
| `engineeringStatus` | `'calculated'` for showers, microwave, TV and computer, `'pending'` or `'developer placeholder'` otherwise |
| `energyKWh` | Energy in kWh |
| `waterLitres` | Water in L |
| `carbonKgCO2e` | Emissions in kg CO₂e |

A confirmed shower stores all three quantities at full precision. Its water field records direct water. The three timed electric appliances store active electricity and its carbon at full precision, with zero direct water. The daily model accounts for standby.

## Developer views

| Key | View |
| --- | --- |
| F1 | Artwork and player |
| F2 | Artwork with one-cell grid |
| F3 | Blocked cells tinted red |
| F4 | Interaction targets tinted teal |

Each key selects one view and preserves movement state. The renderer reads the PNG relative to the project directory. If the file is absent, the same axes show a colored floor and object fallback with transparent empty objects.

[Exported collision and interaction overlay](docs/apartment-overlay.png). Red marks blocked cells, teal marks interaction footprints (including solid fixtures), numbers are interaction IDs, and S marks spawn. The export combines the views for inspection.

## Local MATLAB verification

From the branch's repository root:

```matlab
addpath('locations', 'tests')
test_ecomaxx_movement
test_ecomaxx_apartment
test_ecomaxx_interactions
test_ecomaxx_game_state
test_ecomaxx_daily_routine
test_ecomaxx_campaign
ecomaxx_game
```

Check the bed, both interior doors, the sofa and the kitchen against F2–F4. Resize the figure in both directions and verify that overlay edges stay on the same artwork pixels. Switch back to F1 while standing in a doorway and check that the player stays put. Use both WASD and arrow keys to walk to the bathroom, around the sofa and to the main entrance. Try moving into each solid footprint and past the exterior threshold.

### MATLAB dialog checks

1. At spawn (8, 9), press E and check that nothing opens. At (3, 10), verify the bed confirmation opens directly and cancel it.
2. At (5, 18), check for Shower, Toilet and Washing machine. Cancel the object list, reopen it, choose Shower and cancel the duration list. Neither cancellation should display a confirmation.
3. Confirm each shower duration. At (13, 26), repeat for Microwave and check the Wash dishes options. Open L and check the option, minutes and footprint units for each row (L, kWh and kg CO2e).
4. Try repeated E presses and arrow navigation inside the lists. Check that only one dialog appears at a time and the player stays still. Close dialogs with Cancel, the window close button or OK as applicable. Verify that movement and F1–F4 work immediately afterward without clicking the game.

### Day 1 timed appliance route

Run `ecomaxx_game` → **Start campaign** → **Enable developer mode** → **Day 1**. Use arrows to reach each (row, column), press **E**, select the option and click **OK**. [Apartment map with target IDs](docs/apartment-overlay.png)

1. From the bedroom spawn, move right to (8, 12). Select **60 minutes** for Computer (ID 9).
2. Exit via (9, 15) and (10, 17). At (12, 15), select **60 minutes** for Television (ID 6).
3. Walk along row 14 to column 26, then up to (13, 26). Choose **Microwave** (ID 11) → **Medium warming (3 min)**.

Press **L**. Starting from 07:00, these three rows should end at 08:00, 09:00 and 09:03.

### MATLAB clock and log checks

1. Start a fresh campaign and select Day 1. Check for Day 1, 07:00 and apartment above the artwork. Press L for the empty message. Walk, change developer views, cancel both types of lists and try a placeholder. Verify 07:00 and an empty log.
2. Confirm a Short shower and Medium warming. Check that the HUD advances to 07:05 and then 07:08. Press L and verify exactly two rows in that order, with matching start and end times, durations of 5 and 3 minutes respectively.
3. Try editing cells and pressing movement, E and L keys while the viewer is open. Close with the button, reopen and close with the window control. Verify unchanged rows, time and player position, then check keyboard focus and F1–F4 without a mouse click.
4. Resize the game and verify that the HUD stays clear of the artwork. Review the changed MATLAB files in Code Analyzer, especially the dialog cleanup callbacks.
