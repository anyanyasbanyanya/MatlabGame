function test_ecomaxx_commute_class()
    state = ecomaxx_game_state();
    ids = ecomaxx_ids();
    a = state.config.activities;
    state = take(state, ecomaxx_activity(ids.interaction.shower), 1);
    state = take(state, ecomaxx_activity(ids.interaction.sink), 2);
    state = take(state, ecomaxx_activity(ids.interaction.microwave), 3);
    state = take(state, a.breakfast, 3);

    % Exercise the first append to a Task 005 log with real meal components.
    before = state.activityLog;
    state.activityLog = rmfield(before, 'transportCarbonKgCO2e');
    modes = {'Walking', 'Bus', 'Car'};
    codes = [3 2 1];
    minutes = [30 20 15];
    carbon = [0 0.260 0.425];
    for k = 1:3
        out = take(state, a.outbound, find(strcmp(a.outbound.options, modes{k})));
        assert(isequaln(out.activityLog(1:end-1), before));
        checkLeg(out, modes{k}, codes(k), minutes(k), carbon(k), 'apartment');
        assert(out.arrivalMinutes == out.timeMinutes && strcmp(out.phase, 'university'));
        home = take(out, a.inbound, find(strcmp(a.inbound.options, modes{k})));
        checkLeg(home, modes{k}, codes(k), minutes(k), carbon(k), 'university');
        assert(home.arrivalMinutes == out.timeMinutes && strcmp(home.phase, 'evening'));
        assert(home.completed(6) && strcmp(home.currentLocation, 'apartment'));
    end

    % Bus arrives exactly at the inclusive deadline.
    campus = take(ecomaxx_game_state(520), a.outbound, 2);
    assert(campus.arrivalMinutes == 540 && ~campus.completed(3));
    laptop = [0 30 60];
    energy = [0 0.0325 0.065];
    electricityCarbon = [0 0.01625 0.0325];
    for k = 1:3
        attended = take(campus, a.class, find(a.class.choices == laptop(k)));
        row = attended.activityLog(end);
        assert(row.choice == laptop(k) && strcmp(row.location, 'university'));
        assert(row.durationMinutes == 60 && attended.timeMinutes == 600);
        assert(abs(row.energyKWh - energy(k)) < 1e-12);
        assert(abs(row.electricityCarbonKgCO2e - electricityCarbon(k)) < 1e-12);
        assert(row.carbonKgCO2e == row.electricityCarbonKgCO2e);
        assert(row.transportCarbonKgCO2e == 0 && row.foodCarbonKgCO2e == 0);
        assert(isequal(find(attended.completed), 3));
        assert(isequal(ecomaxx_activity_feedback(row, a.class), ...
            {sprintf('%s (60 min)', row.option), sprintf('Laptop electricity: %g kWh', energy(k)), ...
             sprintf('Electricity-related carbon: %g kg CO2e', electricityCarbon(k))}));
        reject(attended, ecomaxx_activity_result(a.class, 2));
        home = take(attended, a.inbound, 3);
        assert(abs(sum([home.activityLog.transportCarbonKgCO2e]) - 0.685) < 1e-12);
    end

    slots = {a.outbound, a.class, a.inbound};
    starts = {state, campus, campus};
    wrongPhases = {campus, state, state};
    for k = 1:3
        start = starts{k};
        slot = slots{k};
        cancelled = ecomaxx_activity_result(slot, []);
        [after, msg] = ecomaxx_process_activity(start, cancelled);
        assert(isempty(msg) && isequaln(start, after));
        result = ecomaxx_activity_result(slot, 2);
        invalid = result;
        invalid.choice = 17;
        reject(start, invalid);
        invalid = result;
        invalid.durationMinutes = result.durationMinutes + 1;
        reject(start, invalid);
        reject(wrongPhases{k}, result);
        misplaced = start;
        misplaced.currentLocation = wrongPhases{k}.currentLocation;
        reject(misplaced, result);
        limited = start;
        reserve = min(a.inbound.minutes) * (k ~= 3);
        limited.config.cutoff = start.timeMinutes + result.durationMinutes + reserve - 1;
        reject(limited, result);
    end
    disp('Commute and class impacts, attendance, state preservation and cutoff checks passed.');
end

function checkLeg(state, mode, choice, minutes, carbon, location)
    row = state.activityLog(end);
    assert(strcmp(row.option, mode) && row.choice == choice && strcmp(row.location, location));
    assert(row.durationMinutes == minutes && abs(row.transportCarbonKgCO2e - carbon) < 1e-12);
    assert(row.carbonKgCO2e == row.transportCarbonKgCO2e);
    assert(all([row.energyKWh row.electricityCarbonKgCO2e row.foodCarbonKgCO2e] == 0));
    assert(isequal(ecomaxx_activity_feedback(row), ...
        {sprintf('%s - one way (%d min)', mode, minutes), ...
         sprintf('Transport carbon: %.3f kg CO2e', carbon)}));
end

function next = take(state, activity, index)
    [next, msg] = ecomaxx_process_activity(state, ecomaxx_activity_result(activity, index));
    assert(isempty(msg) && numel(next.activityLog) == numel(state.activityLog) + 1);
    row = next.activityLog(end);
    assert(row.startMinutes == state.timeMinutes && row.endMinutes == next.timeMinutes);
    assert(next.timeMinutes - state.timeMinutes == row.durationMinutes);
end

function reject(state, result)
    [after, msg] = ecomaxx_process_activity(state, result);
    assert(~isempty(msg) && isequaln(state, after));
end
