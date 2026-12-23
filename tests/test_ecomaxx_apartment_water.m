function test_ecomaxx_apartment_water()
    state = ecomaxx_game_state();
    ids = ecomaxx_ids();
    i = ids.interaction;
    assert(isequal([i.sink i.toilet i.kitchenSink i.washer], [3 10 14 5]));
    dishes = ecomaxx_activity(i.kitchenSink);
    assert(strcmp(dishes.name, 'Wash dishes'));
    assert(isequal(dishes.options, {'Basin', 'Tap off while scrubbing', 'Running tap'}));
    washer = ecomaxx_activity(i.washer);
    assert(strcmp(ecomaxx_option_label(washer.options{1}, washer.minutes(1)), 'One eco wash (174 min)'));

    % Activity ID, selected choice code, minutes, litres, kWh, kg CO2e.
    cases = [i.sink 1 1 3.8 0 0
             i.sink 2 2 7.6 0 0
             i.sink 3 3 11.4 0 0
             i.toilet 1 1 6 0 0
             i.toilet 1 1 6 0 0
             i.kitchenSink 1 5 7.5 0 0
             i.kitchenSink 2 5 9.5 0 0
             i.kitchenSink 3 5 35.625 0 0
             i.washer 1 174 45 0.50 0.25];
    for k = 1:size(cases, 1)
        activity = ecomaxx_activity(cases(k, 1));
        choice = cases(k, 2);
        modelOptions = eco_options(activity.kind, 'home');
        assert(isequal(activity.options, {modelOptions.label}));
        selected = find([modelOptions.choice] == choice);
        result = ecomaxx_activity_result(activity, selected);
        before = state;
        [state, message] = ecomaxx_process_activity(state, result);
        assert(isempty(message) && numel(state.activityLog) == numel(before.activityLog) + 1);
        if ~isempty(before.activityLog)
            assert(isequaln(before.activityLog, state.activityLog(1:end-1)));
        end
        row = state.activityLog(end);
        assert(row.activityId == activity.id && row.choice == choice);
        assert(strcmp(row.option, modelOptions(selected).label) && strcmp(row.location, 'apartment'));
        assert(strcmp(row.engineeringStatus, 'calculated') && row.durationMinutes == cases(k, 3));
        assert(row.startMinutes == before.timeMinutes && row.endMinutes == state.timeMinutes);
        assert(state.timeMinutes == before.timeMinutes + cases(k, 3));
        impacts = [row.waterLitres row.energyKWh row.carbonKgCO2e];
        assert(all(abs(impacts - cases(k, 4:6)) < 1e-12));
        event = eco_event(activity.kind, row.choice, 'home');
        assert(isequal(impacts, [event.directWaterL event.energyKWh event.carbonKgCO2e]));
        feedback = ecomaxx_activity_feedback(row);
        assert(strcmp(feedback{2}, sprintf('Direct water: %g L', cases(k, 4))));
        if activity.id == i.washer
            assert(strcmp(feedback{3}, 'Cycle electricity: 0.50 kWh'));
            assert(strcmp(feedback{4}, 'Electricity-related carbon: 0.25 kg CO2e'));
        end

        [after, message] = ecomaxx_process_activity(state, ecomaxx_activity_result(activity, []));
        assert(isempty(message) && isequaln(after, state));
        late = state;
        late.timeMinutes = state.config.cutoff - row.durationMinutes + 1;
        checkRejected(late, result);
    end
    methods = state.activityLog([state.activityLog.activityId] == i.kitchenSink);
    assert(isequal([methods.durationMinutes], [5 5 5]));
    assert(isequal([methods.waterLitres], [7.5 9.5 35.625]));

    result = ecomaxx_activity_result(dishes, 2);
    away = state;
    away.currentLocation = 'university';
    checkRejected(away, result);
    away = state;
    away.phase = 'university';
    checkRejected(away, result);
    invalid = result;
    invalid.durationMinutes = 1;
    checkRejected(state, invalid);
    invalid = result;
    invalid.option = 'Unknown method';
    checkRejected(state, invalid);
    disp('Apartment water activity integration tests passed.');
end

function checkRejected(state, result)
    [after, message] = ecomaxx_process_activity(state, result);
    assert(~isempty(message) && isequaln(after, state));
end
