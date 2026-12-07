function test_ecomaxx_apartment()
    [locations, spawns] = ecomaxx_locations();
    map = locations.apartment;
    ids = ecomaxx_ids();
    layers = {'floorMap', 'objectMap', 'collisionMap', 'interactionMap'};
    for k = 1:numel(layers)
        assert(isequal(size(map.(layers{k})), [24, 32]));
    end
    assert(all(ismember(map.floorMap(:), cell2mat(struct2cell(ids.floor)))));
    assert(all(ismember(map.objectMap(:), cell2mat(struct2cell(ids.object)))));
    assert(all(ismember(map.interactionMap(:), cell2mat(struct2cell(ids.interaction)))));
    root = fileparts(fileparts(mfilename('fullpath')));
    info = imfinfo(fullfile(root, 'assets', 'maps', 'apartmentPXL.png'));
    assert(info.Width == 1920 && info.Height == 1440);
    assert(isequal([info.Height, info.Width], 60 * size(map.floorMap)));
    blocked = map.collisionMap;
    assert(islogical(blocked));
    assert(isequal(blocked, map.floorMap == ids.floor.outside | (map.objectMap ~= ids.object.empty & map.objectMap ~= ids.object.entrance)));
    assert(all(all(blocked([1 end], :))) && all(all(blocked(:, [1 end]))));

    start = [spawns.apartment.row, spawns.apartment.col];
    assert(start(1) >= 3 && start(1) <= 9 && start(2) >= 4 && start(2) <= 14);
    assert(~blocked(start(1), start(2)) && map.floorMap(start(1), start(2)) == ids.floor.wood);
    reachable = flood(blocked, start);
    assert(isequal(reachable, ~blocked));
    assert(reachable(5,18) && reachable(8,17) && reachable(18,12));
    assert(reachable(22,30) && map.floorMap(22,30) == ids.floor.threshold);
    assert(reachable(22,29) && blocked(22,31));
    assert(reachable(17,12) && map.floorMap(17,12) == ids.floor.carpet);

    % Independently seal each opening. No shortcuts through adjacent walls.
    shut = blocked;
    shut(9,15) = true;
    bedroom = flood(shut, start);
    assert(~any(any(bedroom(:,16:end))) && ~any(any(bedroom(10:end,:))));
    shut = blocked;
    shut(7,17) = true;
    bathroom = flood(shut, [5,18]);
    assert(~any(any(bathroom(7:end,:))) && ~any(any(bathroom(:,1:15))));
    shut = blocked;
    shut(10,17:18) = true;
    north = flood(shut, start);
    assert(north(5,18) && north(8,17) && ~any(any(north(11:end,:))));

    % Art landmarks are independent of the constructor's placement rules.
    landmarks = {
        'bed', 'bed', 3, 12; 'computer', 'computer', 6, 14;
        'shower', 'shower', 3, 18; 'toilet', 'toilet', 5, 17;
        'sink', 'sink', 6, 16; 'washer', 'washer', 6, 19;
        'tv', 'tv', 11, 11; 'fridge', 'fridge', 10, 21;
        'stove', 'stove', 11, 25; 'oven', 'oven', 12, 25;
        'microwave', 'microwave', 11, 27; 'sink', 'kitchenSink', 14, 28;
        'entrance', 'entrance', 22, 30};
    adjacent = conv2(double(reachable), [0 1 0; 1 0 1; 0 1 0], 'same') > 0;
    checked = false(size(blocked));
    for k = 1:size(landmarks, 1)
        object = ids.object.(landmarks{k,1});
        interaction = ids.interaction.(landmarks{k,2});
        footprint = map.interactionMap == interaction;
        assert(footprint(landmarks{k,3}, landmarks{k,4}));
        assert(all(map.objectMap(footprint) == object));
        assert(any(footprint(:) & adjacent(:)));
        checked = checked | footprint;
    end
    assert(isequal(checked, map.interactionMap ~= ids.interaction.none));
    disp('Apartment layout, collision, connectivity and accessibility tests passed.');
end

function seen = flood(blocked, start)
    seen = false(size(blocked));
    seen(start(1), start(2)) = true;
    % Grow by one cardinal movement per iteration until no new tile is reachable.
    neighbors = [0 1 0; 1 1 1; 0 1 0];
    while true
        expanded = ~blocked & conv2(double(seen), neighbors, 'same') > 0;
        if isequal(expanded, seen)
            return
        end
        seen = expanded;
    end
end
