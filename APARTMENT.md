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

Move one tile with WASD or the arrow keys. Press **E** to interact on the current tile or one tile up, down, left or right. Letter keys require a compatible keyboard layout. With a Russian layout, use arrows for movement and switch to English for E.

With no targets, E does nothing. A single target opens directly. For several targets, select one by name. Choose a duration and press OK to confirm, or cancel either list to leave without confirming. The shower offers 5, 10 and 20 minutes. Microwave warming offers 1, 3 and 5 minutes. Other targets and engineering results show “In development”. The game discards the result after the dialog closes.

### Module interfaces

- `ecomaxx_nearby_interactions(interactionMap, row, col)` returns a row vector of unique nonzero IDs in the search order above, skipping out-of-bounds cells.
- `ecomaxx_activity(id)` returns the interaction ID, display name, option labels and corresponding minutes in `id`, `name`, `options` and `minutes`. Empty options indicate a placeholder.
- `ecomaxx_activity_result(activity, choice)` converts a one-based option index to a struct with `activityId` (the interaction ID), `option` (label), `durationMinutes` and `confirmed`. An empty choice leaves the label and duration empty and confirmation false.
- `ecomaxx_interact(nearby)` handles the MATLAB dialogs. It returns `[]` if no object was selected, an unconfirmed struct for a placeholder or canceled duration, and a confirmed struct on acceptance. Only consume results when `~isempty(result) && result.confirmed`.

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
ecomaxx_game
```

Check the bed, both interior doors, the sofa and the kitchen against F2–F4. Resize the figure in both directions and verify that overlay edges stay on the same artwork pixels. Switch back to F1 while standing in a doorway and check that the player stays put. Use both WASD and arrow keys to walk to the bathroom, around the sofa and to the main entrance. Try moving into each solid footprint and past the exterior threshold.

### MATLAB dialog checks

1. At spawn (8, 9), press E and check that nothing opens. At (3, 10), verify the bed placeholder opens directly.
2. At (5, 18), check for Shower, Toilet and Washing machine. Cancel the object list, reopen it, choose Shower and cancel the duration list. Neither cancellation should display a confirmation.
3. Confirm each shower duration. At (13, 26), repeat for Microwave and check the Kitchen sink placeholder. Verify the selected label and minutes in each confirmation and that engineering results remain pending.
4. Try repeated E presses and arrow navigation inside the lists. Check that only one dialog appears at a time and the player stays still. Close dialogs with Cancel, the window close button or OK as applicable. Verify that movement and F1–F4 work immediately afterward without clicking the game.
