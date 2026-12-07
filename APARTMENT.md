# Apartment grid and placeholder IDs

The apartment uses 24 rows and 18 columns. Coordinates are one-based, with row 1 at the top. The location constructor supplies the bedroom spawn at (5, 5).

| Layer | Stable IDs |
| --- | --- |
| Floor | 0 outside, 1 wood, 2 tile, 3 carpet, 4 threshold |
| Object | 0 empty (transparent), 1 wall, 2 bed, 3 sofa, 4 table, 5 fridge, 6 stove, 7 sink, 8 shower, 9 washer, 10 TV, 11 lamp |
| Interaction | 0 none, 1 fridge, 2 stove, 3 sink, 4 shower, 5 washer, 6 TV, 7 lamp |

The numeric namespaces are independent. Append new IDs in `ecomaxx_ids.m` and add the corresponding floor or object color in `ecomaxx_render_map.m`. The renderer draws colored tile footprints with a fixed RGB lookup. The constructor builds collision from outside space and solid objects. Interaction IDs mark the fixture footprint for future use from an adjacent walkable tile.

## Placeholder placement

The authoritative layout and rendering reference is [the apartment pixel art](assets/maps/apartmentPXL.png). Its 1920 × 1440 canvas is landscape (4:3). The table below describes the current provisional implementation.

For the revision, the proposed grid is **24 rows × 32 columns** over the full canvas, including exterior space. This gives square 60 × 60 pixel cells, retains the existing row count and gives the bedroom and bathroom doorways roughly two cells of clearance. The artwork puts the bedroom in the upper left, the bathroom above a short corridor, and the kitchen along the upper and right edges of the living room. The logical grid and collision footprints await review.

| Area | Placement (row, column) |
| --- | --- |
| Bedroom | Northwest, bed and lamp. The only door is (10, 7), onto the corridor. |
| Bathroom | Northeast, sink, shower and washer. The only door is (10, 13), onto the corridor. |
| Corridor | Rows 11–13. A three-tile opening at row 14, columns 8–10 leads into the living room. |
| Living room | South, with sofa, carpet, table, TV, fridge and stove. |
| Main entrance | Walkable threshold at (19, 17) on the right wall. The exterior tile immediately east is blocked. |

## Local MATLAB verification

From the project root, run:

```matlab
addpath('locations', 'tests')
test_ecomaxx_movement
test_ecomaxx_apartment
ecomaxx_game
```

Check that empty object tiles reveal the underlying floor. Walk from the bedroom through its doorway into the corridor. Enter the bathroom, return to the corridor, then walk into the living room and up to its right-hand entrance. Try stepping into a wall, piece of furniture and the outside tile at the entrance. Each rejected move should leave the player rectangle in place. Check WASD and arrow keys and walk up to each fixture from a neighboring tile.
