function test_ecomaxx_locations()
    [maps, spawns] = ecomaxx_locations();
    ids = ecomaxx_ids();
    i = ids.interaction;
    checkMap(maps.street, spawns.street, [58 128], [i.apartment i.taxi i.bus i.crossing]);
    checkMap(maps.university, spawns.university, [60 90], [i.class i.lunch i.exit]);
    root = fileparts(fileparts(mfilename('fullpath')));
    streetInfo = imfinfo(fullfile(root,'assets','maps',maps.street.artwork));
    roomInfo = imfinfo(fullfile(root,'assets','maps',maps.university.artwork));
    assert(streetInfo.Width == 2048 && streetInfo.Height == 928);
    assert(roomInfo.Width == 2048 && roomInfo.Height == 1365);
    street = maps.street.collisionMap;
    assert(~street(maps.street.returnCell(1), maps.street.returnCell(2)));
    assert(street(10,37) && street(21,54) && street(22,79) && street(31,85));
    assert(~street(31,118) && all(~street(25,37:118)));
    room = maps.university.collisionMap;
    assert(room(30,31) && room(34,18) && room(40,9) && room(13,48));
    assert(room(20,74) && room(18,85) && ~room(48,31) && ~room(37,20));
    player = struct('row', 21, 'col', 1, 'speed', 1);
    [next, moved] = ecomaxx_move_player(player, 'leftarrow', street);
    assert(~moved && isequal(player, next));
    player.col = 47;
    [~, moved] = ecomaxx_move_player(player, 'd', street);
    assert(~moved);

    campaign = ecomaxx_campaign_state('new', false);
    [~, initial] = ecomaxx_campaign_state('start', campaign, 1);
    use = @ecomaxx_map_interaction;
    [home, view] = use(initial, 'apartment', i.entrance);
    assert(strcmp(view,'street') && isequaln(home,initial));
    [again, view] = use(home, view, i.apartment);
    assert(strcmp(view,'apartment') && isequaln(again,initial));

    travel = @(varargin) 'Travel';
    cancel = @(varargin) 'Cancel';
    a = home.config.activities;
    stops = [i.crossing i.bus i.taxi];
    selection = 1;
    for k = 1:3
        [same, view] = use(home,'street',stops(k),@pick,cancel);
        assert(strcmp(view,'street') && isequaln(same,home));
        [campus, view] = use(home,'street',stops(k),@pick,travel);
        expected = apply(home,a.outbound,k);
        assert(strcmp(view,'university') && isequaln(campus,expected));
        assert(numel(campus.activityLog) == 1 && campus.arrivalMinutes == campus.timeMinutes);
        for selection = 1:numel(a.class.options)
            attended = use(campus,view,i.class,@pick);
            assert(isequaln(attended,apply(campus,a.class,selection)) && attended.completed(3));
        end
        for selection = 1:numel(a.lunch.options)
            fed = use(attended,view,i.lunch,@pick);
            assert(isequaln(fed,apply(attended,a.lunch,selection)) && fed.completed(4));
        end
        selection = 0;
        [same, location] = use(fed,view,i.exit,@pick);
        assert(isequaln(same,fed) && strcmp(location,view));
        selection = k;
        [back, view] = use(fed,view,i.exit,@pick);
        assert(strcmp(view,'street') && isequaln(back,apply(fed,a.inbound,k)));
        assert(back.completed(6) && numel(back.activityLog) == 4);
        [same, view] = use(back,view,stops(k),@pick,travel);
        assert(strcmp(view,'street') && isequaln(same,back));
        [same, view] = use(back,view,i.apartment);
        assert(strcmp(view,'apartment') && isequaln(same,back));
    end
    home.timeMinutes = home.config.deadline - a.outbound.minutes(1) + 1;
    late = use(home,'street',i.crossing,@pick,travel);
    late = use(late,'university',i.class,@pick);
    assert(~late.completed(3));
    home.timeMinutes = home.config.cutoff;
    [same, view, ~, message] = use(home,'street',i.taxi,@pick,travel);
    assert(~isempty(message) && strcmp(view,'street') && isequaln(same,home));
    disp('Map connectivity, physical interactions and round trips passed.');

    function [index, ok] = pick(varargin)
        index = selection;
        ok = selection > 0;
    end
end

function after = apply(before, activity, index)
    after = ecomaxx_process_activity(before, ecomaxx_activity_result(activity,index));
end

function checkMap(map, spawn, dims, required)
    blocked = map.collisionMap;
    assert(isequal(dims,size(blocked),size(map.floorMap),size(map.objectMap),size(map.interactionMap)));
    assert(~blocked(spawn.row,spawn.col));
    seen = false(dims);
    seen(spawn.row,spawn.col) = true;
    neighbors = [0 1 0; 1 0 1; 0 1 0];
    while true
        adjacent = conv2(double(seen),neighbors,'same') > 0;
        expanded = seen | (adjacent & ~blocked);
        if isequal(seen,expanded), break; end
        seen = expanded;
    end
    assert(isequal(seen,~blocked));
    for id = required
        [r,c] = find(map.interactionMap == id & adjacent,1);
        assert(~isempty(r));
        [dr,dc] = find(seen(r-1:r+1,c-1:c+1) & neighbors,1);
        nearby = ecomaxx_nearby_interactions(map.interactionMap,r+dr-2,c+dc-2);
        assert(isequal(nearby,id));
    end
end
