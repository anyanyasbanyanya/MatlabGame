function [room, spawn] = ecomaxx_cafeteria()
    ids = ecomaxx_ids();
    f = ids.floor;
    o = ids.object;
    i = ids.interaction;
    room.name = "University";
    room.artwork = 'university.png';
    floorMap = repmat(f.outside, 60, 90);
    objects = zeros(size(floorMap));
    targets = zeros(size(floorMap));

    % The dividing wall stops above the passage on rows 46-50.
    floorMap(25:50, 6:30) = f.wood;
    floorMap(46:50, 31:33) = f.wood;
    floorMap(12:50, 34:86) = f.wood;
    floorMap(8:11, 41:86) = f.wood;
    floorMap(6:7, 69:86) = f.wood;
    floorMap(51:52, 50:58) = f.threshold;
    floorMap(53:55, 52:56) = f.threshold;

    objects(25:27, 11:23) = o.wall;
    objects(27:30, 6:8) = o.obstacle;
    objects(31:36, 7:29) = o.counter;
    targets(36, 7:29) = i.lunch;
    objects([38:42 44:48], 7:12) = o.table;
    objects(38:42, 23:29) = o.table;
    objects(44:48, 20:25) = o.table;

    % Pool tables, basketball, air hockey, arcade and side counter.
    objects(11:16, [44:53 57:66]) = o.table;
    objects([20:28 40:47], [40:46 51:57 62:67]) = o.table;
    objects(31:36, [40:50 58:67]) = o.table;
    objects(6:12, 71:75) = o.obstacle;
    objects(6:11, 79:85) = o.table;
    objects(18:23, 71:78) = o.table;
    objects(14:26, 84:86) = o.obstacle;
    objects(27:29, 85:86) = o.obstacle;
    objects(30:48, 79:86) = o.counter;
    objects(49:50, 82:86) = o.counter;
    targets(50, 48:49) = i.class;
    targets(55, 52:56) = i.exit;

    room.floorMap = floorMap;
    room.objectMap = objects;
    room.collisionMap = floorMap == f.outside | objects ~= o.empty;
    room.interactionMap = targets;
    spawn = struct('row', 52, 'col', 54);
end
