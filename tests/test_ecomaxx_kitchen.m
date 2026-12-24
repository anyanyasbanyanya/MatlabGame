function test_ecomaxx_kitchen()
    state = ecomaxx_game_state();
    ids = ecomaxx_ids();
    i = ids.interaction;
    locations = ecomaxx_locations();
    map = locations.apartment;
    stove = ecomaxx_nearby_interactions(map.interactionMap, 13, 24);
    oven = ecomaxx_nearby_interactions(map.interactionMap, 13, 25);
    assert(stove == i.stove && oven == i.oven);
    assert(~map.collisionMap(13, 24) && ~map.collisionMap(13, 25));

    % Keep a meal with cooking allocation in the log throughout the test.
    state = ecomaxx_process_activity(state, ecomaxx_activity_result(state.config.activities.breakfast, 5));
    assert(numel(state.activityLog) == 1 && state.activityLog.energyKWh == .9);

    kinds = {'kettle', 'stove', 'oven'};
    fills = [.25 .585 1.7];
    minutes = [1 2 6];
    for kindIndex = 1:numel(kinds)
        kind = kinds{kindIndex};
        options = eco_options(kind, 'home');
        for k = 1:numel(options)
            target = stove;
            switch kind
                case 'kettle'
                    answers = [2 k];
                case 'stove'
                    answers = [1 k];
                case 'oven'
                    answers = k;
                    target = oven;
            end
            result = ecomaxx_interact(target, state, @pick);
            assert(isempty(answers) && isequal(result.choice, options(k).choice));
            before = state;
            [state, message] = ecomaxx_process_activity(state, result);
            row = state.activityLog(end);
            event = eco_event(kind, options(k).choice, 'home');
            assert(isempty(message) && numel(state.activityLog) == numel(before.activityLog)+1);
            assert(isequaln(before.activityLog, state.activityLog(1:end-1)));
            assert(row.activityId == i.(kind) && isequal(row.choice, event.choice));
            assert(row.startMinutes == before.timeMinutes && row.endMinutes == state.timeMinutes);
            assert(state.timeMinutes == before.timeMinutes + event.durationMinutes);
            assert(row.durationMinutes == event.durationMinutes && strcmp(row.option, options(k).label));
            assert(isequal([row.energyKWh row.waterLitres row.lifecycleWaterL row.carbonKgCO2e ...
                row.foodCarbonKgCO2e row.electricityCarbonKgCO2e], ...
                [event.energyKWh event.directWaterL event.lifecycleWaterL event.carbonKgCO2e ...
                event.foodCarbonKgCO2e event.electricityCarbonKgCO2e]));
            lines = ecomaxx_activity_feedback(row);
            assert(~isempty(strfind(lines{1}, row.option)));
            if strcmp(kind, 'kettle')
                d = ceil(k/3);
                f = mod(k-1,3)+1;
                footprint = [30 140];
                ingredient = [.0352 .168];
                assert(isequal(row.choice, [d f]) && row.waterLitres == fills(f));
                assert(row.lifecycleWaterL == footprint(d) && abs(row.foodCarbonKgCO2e-ingredient(d)) < 1e-12);
                assert(row.durationMinutes == minutes(f));
                if f == 1
                    assert(abs(row.energyKWh-.02736) < 1e-6);
                end
                if d == 2
                    assert(row.energyKWh == state.activityLog(end-3).energyKWh);
                end
                assert(numel(lines) == 5);
            elseif strcmp(kind, 'stove') && row.choice == 10
                assert(row.energyKWh == .25 && row.electricityCarbonKgCO2e == .125);
            elseif strcmp(kind, 'oven') && row.choice == 30
                assert(row.energyKWh == .6 && row.electricityCarbonKgCO2e == .3);
            end
        end
    end

    scripts = {0, [1 0], [1 1 0], [1 2 0], [2 0]};
    for k = 1:numel(scripts)
        answers = scripts{k};
        [result, finish] = ecomaxx_interact([stove oven], state, @pick);
        assert(isempty(answers) && ~finish && isequaln(state, ecomaxx_process_activity(state, result)));
    end
    answers = [2 1];
    valid = ecomaxx_interact(stove, state, @pick);
    repeated = ecomaxx_process_activity(state, valid);
    assert(isequaln(state.activityLog, repeated.activityLog(1:end-1)));
    assert(isequal(repeated.activityLog(end).choice, [1 1]));
    invalid = {0, 1, [], [1 0], [1 4], [3 1], [1 1.5], [2 1], [1;1], [1 1 1]};
    for k = 1:numel(invalid)
        bad = valid;
        bad.choice = invalid{k};
        reject(state, bad);
    end
    reject(state, rmfield(valid, 'choice'));
    state.timeMinutes = state.config.cutoff;
    reject(state, valid);
    disp('Kitchen picker, mixed log, footprint and cutoff checks passed.');

    function [index, ok] = pick(varargin)
        index = answers(1);
        answers(1) = [];
        ok = index > 0;
        labels = varargin{find(strcmp(varargin, 'ListString'))+1};
        if strcmp(varargin{2}, 'Kettle') && ok
            assert(~isempty(strfind(labels{index}, sprintf('%g L', fills(mod(index-1,3)+1)))));
            assert(~isempty(strfind(labels{index}, sprintf('%d min', minutes(mod(index-1,3)+1)))));
        end
    end
end

function reject(state, result)
    [after, message] = ecomaxx_process_activity(state, result);
    assert(~isempty(message) && isequaln(after, state));
end
