function [apartment, spawn] = ecomaxx_apartment()
    apartment.artwork = 'apartmentPXL.png';
    ids = ecomaxx_ids();
    f = ids.floor;
    o = ids.object;
    i = ids.interaction;
    floorMap = repmat(f.outside, 24, 32);
    objectMap = zeros(size(floorMap));

    % Outline in 60-pixel cells, including cells that straddle exterior walls.
    floorMap(2:10, 3:15) = f.wood;       % bedroom
    floorMap(1:7, 16:20) = f.tile;       % bathroom
    floorMap(7:10, 16:19) = f.wood;      % corridor
    floorMap(11:23, 7:30) = f.wood;      % living room
    floorMap(9:10, 20:30) = f.wood;      % kitchen projects north
    floorMap(24, 7:30) = f.wood;
    floorMap(15:20, 10:20) = f.carpet;
    objectMap(2, 3:15) = o.wall;
    objectMap(2:10, [3 15]) = o.wall;
    objectMap(10, 3:15) = o.wall;
    objectMap(1, 16:20) = o.wall;
    objectMap(2:7, [16 20]) = o.wall;
    objectMap(7, 16:20) = o.wall;
    objectMap(7:10, 19) = o.wall;
    objectMap(9, 20:30) = o.wall;
    objectMap(11, 7:15) = o.wall;
    objectMap(11:23, 7:8) = o.wall;     % includes projecting west window
    objectMap(10:24, 30) = o.wall;
    objectMap(23:24, 7:30) = o.wall;    % bottom wall cuts through row 23

    % Door leaves and frames occupy only part of a cell.
    objectMap(8, 16) = o.wall;
    objectMap(9, 15:16) = o.empty;
    floorMap(9, 15:16) = f.threshold;
    objectMap(7, 17) = o.empty;
    floorMap(7, 17) = f.threshold;
    floorMap(10, 17:18) = f.threshold;
    objectMap(10, 16) = o.wall;         % west jamb of the corridor opening
    objectMap(22, 30) = o.entrance;
    floorMap(22, 30) = f.threshold;

    % Bedroom and bathroom fixtures.
    objectMap(2:5, 11:14) = o.bed;
    objectMap(5:8, 4:7) = o.chair;
    objectMap(5:7, 11:12) = o.chair;
    objectMap(5:8, 13:15) = o.computer;
    objectMap(2:4, 16:20) = o.shower;
    objectMap(4:5, 16:17) = o.toilet;
    objectMap(6:7, 16) = o.sink;
    objectMap(5:7, 19:20) = o.washer;

    % Living room and L-shaped kitchen.
    objectMap(11:13, 9:14) = o.tv;
    objectMap(15:20, 18:20) = o.sofa;
    objectMap(20:23, 9:11) = o.chair;
    objectMap(20:23, 14:18) = o.table;
    objectMap(9:13, 20:22) = o.fridge;
    objectMap(10:12, 23:29) = o.counter;
    objectMap(10:12, 24:25) = o.stove;
    objectMap(12, 25) = o.oven;
    objectMap(10:12, 26:29) = o.microwave;
    objectMap(12:16, 27:30) = o.counter;
    objectMap(13:14, 27:29) = o.sink;

    interact = zeros(size(floorMap));
    fixtures = {'bed','computer','shower','toilet','washer','tv','fridge', ...
                'stove','microwave','oven','entrance','sink'};
    for k = 1:numel(fixtures)
        key = fixtures{k};
        interact(objectMap == o.(key)) = i.(key);
    end
    % The approach side of the sink includes the front edge of its cabinet.
    interact(13:14, 27:29) = i.kitchenSink;

    apartment.name = "Apartment";
    apartment.floorMap = floorMap;
    apartment.objectMap = objectMap;
    apartment.collisionMap = floorMap == f.outside | ...
                             (objectMap ~= o.empty & objectMap ~= o.entrance);
    apartment.interactionMap = interact;
    spawn = struct('row', 8, 'col', 9);
end
