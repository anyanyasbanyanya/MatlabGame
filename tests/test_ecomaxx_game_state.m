function test_ecomaxx_game_state()
    state = ecomaxx_game_state();
    assert(state.day == 1 && strcmp(state.currentLocation, 'apartment'));
    assert(state.timeMinutes == 420 && isempty(state.activityLog));
    assert(strcmp(ecomaxx_format_time(state.timeMinutes), '07:00'));
    assert(strcmp(ecomaxx_format_time(0), '00:00'));
    assert(strcmp(ecomaxx_format_time(65), '01:05'));
    assert(strcmp(ecomaxx_format_time(1439), '23:59'));

    ids = ecomaxx_ids();
    shower = ecomaxx_activity(ids.interaction.shower);
    microwave = ecomaxx_activity(ids.interaction.microwave);
    activities = [shower microwave];
    durations = [5 10 20 1 3 5];
    times = [420 425 435 455 456 459 464];
    for k = 1:numel(durations)
        activity = activities(ceil(k / 3));
        choice = mod(k - 1, 3) + 1;
        result = ecomaxx_activity_result(activity, choice);
        previous = state.activityLog;
        state = ecomaxx_process_activity(state, result);
        assert(numel(state.activityLog) == k);
        assert(k == 1 || isequaln(state.activityLog(1:k-1), previous));
        entry = state.activityLog(k);
        assert(entry.activityId == activity.id);
        assert(strcmp(entry.option, activity.options{choice}));
        assert(strcmp(entry.location, state.currentLocation));
        assert(entry.startMinutes == times(k) && entry.endMinutes == times(k+1));
        assert(state.timeMinutes == entry.endMinutes);
        assert(entry.durationMinutes == durations(k));
        if activity.id == microwave.id
            assert(strcmp(entry.engineeringStatus, 'pending'));
            assert(isnan(entry.energyKWh) && isnan(entry.waterLitres) && isnan(entry.carbonKgCO2e));
            assert(isequal(ecomaxx_activity_feedback(entry), ...
                {sprintf('%s (%d min)', entry.option, entry.durationMinutes), ...
                 'Engineering results: In development'}));
        else
            assert(strcmp(entry.engineeringStatus, 'calculated'));
        end
    end

    placeholder = ecomaxx_activity(ids.interaction.bed);
    ignored = {[], ecomaxx_activity_result(shower, []), ...
        ecomaxx_activity_result(placeholder, [])};
    for k = 1:numel(ignored)
        assert(isequaln(state, ecomaxx_process_activity(state, ignored{k})));
    end

    result = ecomaxx_activity_result(shower, 1);
    invalid = {[], 0, -1, 1.5, Inf, NaN, [1 2], 1i, '5', true, realmax};
    snapshot = state;
    for k = 1:numel(invalid)
        result.durationMinutes = invalid{k};
        rejected = false;
        try
            state = ecomaxx_process_activity(state, result);
        catch
            rejected = true;
        end
        assert(rejected && isequaln(snapshot, state));
    end

    state = ecomaxx_game_state(1439);
    state = ecomaxx_process_activity(state, ecomaxx_activity_result(microwave, 1));
    assert(strcmp(ecomaxx_format_time(state.timeMinutes), '24:00'));
    state = ecomaxx_process_activity(state, ecomaxx_activity_result(shower, 1));
    assert(strcmp(ecomaxx_format_time(state.timeMinutes), '24:05'));
    assert(state.day == 1 && isequal([state.activityLog.startMinutes], [1439 1440]));
    assert(isequal([state.activityLog.endMinutes], [1440 1445]));
    disp('Game state, clock and activity log tests passed.');
end
