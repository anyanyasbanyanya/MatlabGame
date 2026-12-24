function test_ecomaxx_interactions()
    root = fileparts(fileparts(mfilename('fullpath')));
    addpath(fullfile(root, 'engineering', 'models'));
    ids = ecomaxx_ids();
    i = ids.interaction;
    detect = @ecomaxx_nearby_interactions;
    map = zeros(3);
    assert(isempty(detect(map, 2, 2)));
    map([1 3], [1 3]) = i.bed;
    assert(isempty(detect(map, 2, 2))); % diagonals
    map(2, 2) = i.entrance;
    assert(isequal(detect(map, 2, 2), i.entrance));
    map(2, 2) = 0;
    map(1, 2) = i.stove;
    assert(isequal(detect(map, 2, 2), i.stove));
    map(3, 2) = i.oven;
    map(2, 1) = i.stove;
    map(2, 3) = i.fridge;
    assert(isequal(detect(map, 2, 2), [i.stove i.oven i.fridge]));
    assert(isequal(detect(map, 1, 1), [i.bed i.stove]));
    assert(isequal(detect(map, 3, 3), [i.bed i.fridge i.oven]));
    assert(isequal(detect(i.tv, 1, 1), i.tv));

    locations = ecomaxx_locations();
    apartment = locations.apartment;
    targets = apartment.interactionMap;
    assert(~apartment.collisionMap(5, 18));
    assert(isequal(detect(targets, 5, 18), [i.shower i.toilet i.washer]));
    assert(isequal(detect(targets, 13, 26), [i.microwave i.kitchenSink]));
    assert(isequal(detect(targets, 22, 30), i.entrance));

    for id = unique(targets(targets ~= 0)).'
        activity = ecomaxx_activity(id);
        assert(activity.id == id && ~isempty(activity.name));
        result = ecomaxx_activity_result(activity, []);
        assert(~result.confirmed && isempty(result.option) && isempty(result.durationMinutes));
        if ~ismember(id, [i.shower i.microwave i.tv i.computer i.sink i.toilet i.kitchenSink i.washer i.stove i.oven])
            assert(isempty(activity.options) && isempty(activity.minutes));
        end
    end
    checkOptions(i.shower, {'Short', 'Medium', 'Long'}, [5 10 20]);
    checkOptions(i.microwave, {'Short warming', 'Medium warming', 'Long warming'}, [1 3 5]);
    disp('Interaction detection and activity tests passed.')
end

function checkOptions(id, options, minutes)
    activity = ecomaxx_activity(id);
    assert(isequal(activity.options, options) && isequal(activity.minutes, minutes));
    for k = 1:numel(options)
        result = ecomaxx_activity_result(activity, k);
        assert(result.confirmed && result.activityId == id);
        assert(strcmp(result.option, options{k}) && result.durationMinutes == minutes(k));
    end
end
