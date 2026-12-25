function test_ecomaxx_meals()
    morning = ecomaxx_game_state();
    ids = ecomaxx_ids();
    morning = take(morning, ecomaxx_activity(ids.interaction.microwave), 2);
    morning = take(morning, ecomaxx_activity(ids.interaction.kitchenSink), 3);
    a = morning.config.activities;
    campus = take(morning, a.outbound, 2);
    campus = take(campus, a.class, 1);
    evening = take(campus, a.inbound, 3);
    starts = {morning, campus, evening};
    slots = {a.breakfast, a.lunch, a.dinner};
    locations = {'apartment', 'university', 'apartment'};
    meals = eco_meals();
    components = {'transportCarbonKgCO2e','lifecycleWaterL','foodCarbonKgCO2e','electricityCarbonKgCO2e'};

    for s = 1:numel(slots)
        slot = slots{s};
        before = starts{s};
        assert(isequal(slot.choices, 1:6) && isequal(slot.options, {meals.name}));
        for k = 1:6
            recipe = meals(k);
            duration = recipe.homeMinutes;
            if s == 2
                duration = 15;
            end
            if s == 2
                answers = k;
                result = ecomaxx_university(before, ids.interaction.lunch, @pick);
            elseif ismember(k, [2 3 4 6])
                answers = [1 find([2 3 4 6] == k)];
                result = ecomaxx_interact(ids.interaction.stove, before, @pick);
            elseif k == 1
                answers = [2 1];
                result = ecomaxx_interact(ids.interaction.stove, before, @pick);
            else
                answers = 1;
                result = ecomaxx_interact(ids.interaction.oven, before, @pick);
            end
            assert(isempty(answers));
            [after, msg] = ecomaxx_process_activity(before, result);
            assert(isempty(msg) && after.timeMinutes == before.timeMinutes + duration);
            assert(isequaln(after.activityLog(1:end-1), before.activityLog));
            row = after.activityLog(end);
            assert(row.choice == recipe.id && row.activityId == slot.id);
            assert(strcmp(row.option, recipe.name) && strcmp(row.location, locations{s}));
            assert(row.durationMinutes == duration && row.startMinutes == before.timeMinutes);
            assert(row.endMinutes == after.timeMinutes && strcmp(row.engineeringStatus, 'calculated'));
            actual = [row.energyKWh row.waterLitres row.lifecycleWaterL row.foodCarbonKgCO2e ...
                row.electricityCarbonKgCO2e row.carbonKgCO2e];
            expected = [recipe.energyKWh recipe.directWaterL recipe.lifecycleWaterL ...
                recipe.foodCarbonKgCO2e recipe.electricityCarbonKgCO2e recipe.carbonKgCO2e];
            assert(all(abs(expected - actual) < 1e-10));
            if recipe.id == 1
                assert(row.energyKWh == 0);
            end
            if recipe.id == 3
                assert(all(abs(actual - [0.375 5.85 188.5 0.44695 0.1875 0.63445]) < 1e-10));
                assert(duration == 25 || (s == 2 && duration == 15));
            end
            assert(isequal(after.completed & ~before.completed, [before.config.rules.activityId] == slot.id));
            check_log_footprint(row, expected(1), expected(2), expected(3), expected(6));
            rejected(after, ecomaxx_activity_result(slot, mod(k,6) + 1));
        end
        cancelled = ecomaxx_activity_result(slot, []);
        assert(isequaln(before, ecomaxx_process_activity(before, cancelled)));
        invalid = result;
        invalid.option = 'Unknown recipe';
        rejected(before, invalid);
        invalid = result;
        invalid.durationMinutes = result.durationMinutes + 1;
        rejected(before, invalid);
        rejected(starts{mod(s,3)+1}, result);
        misplaced = before;
        misplaced.currentLocation = 'university';
        if s == 2
            misplaced.currentLocation = 'apartment';
        end
        rejected(misplaced, result);
        late = before;
        reserve = 0;
        if s == 2
            reserve = min(a.inbound.minutes);
        end
        late.timeMinutes = late.config.cutoff - result.durationMinutes - reserve + 1;
        rejected(late, result);
    end

    % Appending to a Task 004 log preserves both calculated and pending rows.
    legacy = campus;
    legacy.activityLog = rmfield(campus.activityLog, components);
    % Both trips and classes were placeholders in that schema.
    for k = 3:4
        legacy.activityLog(k).engineeringStatus = 'developer placeholder';
        legacy.activityLog(k).choice = [];
        legacy.activityLog(k).energyKWh = NaN;
        legacy.activityLog(k).waterLitres = NaN;
        legacy.activityLog(k).carbonKgCO2e = NaN;
    end
    detail = ecomaxx_log_footprint(legacy.activityLog(3));
    assert(isequal(detail, {'Electricity (kWh): Pending', 'Direct water (L): Pending', ...
        'Lifecycle water (L): Pending', 'Total carbon (kg CO2e): Pending'}));
    updated = take(legacy, a.lunch, 3);
    assert(isequaln(rmfield(updated.activityLog(1:end-1), components), legacy.activityLog));
    assert(isequaln(updated.activityLog(1:2), campus.activityLog(1:2)));
    for k = 3:4
        row = updated.activityLog(k);
        assert(all(isnan([row.transportCarbonKgCO2e row.lifecycleWaterL ...
            row.foodCarbonKgCO2e row.electricityCarbonKgCO2e])));
    end
    disp('All 18 meal choices, feedback, rejection and log compatibility checks passed.');
    function [index, ok] = pick(varargin)
        index = answers(1);
        answers(1) = [];
        ok = true;
        if isempty(answers)
            labels = varargin{find(strcmp(varargin, 'ListString'))+1};
            if s == 2
                count = 6;
            elseif ismember(k, [2 3 4 6])
                count = 4;
            else
                count = 1;
            end
            assert(numel(labels) == count);
        end
    end
end

function next = take(state, activity, choice)
    [next, msg] = ecomaxx_process_activity(state, ecomaxx_activity_result(activity, choice));
    assert(isempty(msg) && numel(next.activityLog) == numel(state.activityLog) + 1);
end

function rejected(state, result)
    [next, msg] = ecomaxx_process_activity(state, result);
    assert(~isempty(msg) && isequaln(state, next));
end
