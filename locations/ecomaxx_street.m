function [street, spawn] = ecomaxx_street()
    ids = ecomaxx_ids();
    f = ids.floor;
    o = ids.object;
    i = ids.interaction;
    street.name = "Street";
    street.artwork = 'street.png';
    street.returnCell = [22 46];
    floorMap = repmat(f.outside, 58, 128);
    objects = zeros(size(floorMap));
    targets = zeros(size(floorMap));

    % 16 px cells. The clear curb below the taxi and shelter joins both ends.
    floorMap(20:25, 1:124) = f.tile;
    floorMap(17:19, 34:39) = f.threshold;
    targets(17, 34:39) = i.apartment;
    objects(20:21, 14:18) = o.obstacle;
    objects(20:23, 26:27) = o.obstacle;
    objects(20:23, 43:44) = o.lamp;
    objects(20:23, 48:61) = o.vehicle;
    targets(20:23, [48 61]) = i.taxi;
    targets(23, 49:60) = i.taxi;
    objects(20:24, 67) = o.obstacle;
    objects(20:24, 70:88) = o.shelter;
    targets(21:24, 67) = i.bus;
    targets(24, 70:88) = i.bus;
    objects(20:23, 89:91) = o.obstacle;
    objects(20:24, 95:96) = o.lamp;
    objects(20:21, 99:108) = o.counter;
    objects(20:22, 114:115) = o.obstacle;
    objects(20:24, 119:120) = o.lamp;

    % Main road, side street and paved paths around the lower buildings.
    floorMap(26:37, :) = f.tile;
    floorMap(:, 125:128) = f.tile;
    floorMap(38, 1:65) = f.tile;
    floorMap(39:40, 14:20) = f.tile;
    floorMap(41:47, 14:17) = f.tile;
    floorMap(39:41, 28:46) = f.tile;
    floorMap(42:43, 36:46) = f.tile;
    floorMap(44:46, 36:40) = f.tile;
    objects(35:46, 45:46) = o.lamp;
    objects(36, 68:71) = o.obstacle;
    objects(37, 66:73) = o.obstacle;

    % Zebra crossing and the opposite pavement, bounded by roofs and trees.
    floorMap(26:37, 117:120) = f.threshold;
    targets(26:37, 117:120) = i.crossing;
    floorMap(38, 76:121) = f.tile;
    floorMap(39:40, 76:80) = f.tile;
    floorMap(39:40, 85:124) = f.tile;
    floorMap(41:43, 122:124) = f.tile;
    floorMap(44:54, 123:124) = f.tile;
    floorMap(41:44, 118:119) = f.tile;
    floorMap(41:43, 120:121) = f.tile;
    floorMap(41:42, 85:90) = f.tile;

    street.floorMap = floorMap;
    street.objectMap = objects;
    street.collisionMap = floorMap == f.outside | objects ~= o.empty;
    street.interactionMap = targets;
    spawn = struct('row', 18, 'col', 37);
end
