function test_ecomaxx_timed_appliances()
    state = ecomaxx_game_state();
    ids = ecomaxx_ids();
    kinds = {'microwave', 'tv', 'computer'};
    durations = [1 3 5; 30 60 120; 30 60 120];
    middleImpacts = [0.050 0.025; 0.120 0.060; 0.300 0.150];

    for k = 1:numel(kinds)
        kind = kinds{k};
        activity = ecomaxx_activity(ids.interaction.(kind));
        options = eco_options(kind, 'home');
        assert(isequal(activity.options, {options.label}));
        assert(isequal(activity.minutes, durations(k,:)));
        for choice = [1 2 3 2]  % Repeat the same selection after a different use.
            before = state;
            minutes = durations(k, choice);
            result = ecomaxx_activity_result(activity, choice);
            [state, message] = ecomaxx_process_activity(state, result);
            assert(isempty(message) && numel(state.activityLog) == numel(before.activityLog) + 1);
            if ~isempty(before.activityLog)
                assert(isequaln(state.activityLog(1:end-1), before.activityLog));
            end
            entry = state.activityLog(end);
            assert(entry.activityId == activity.id && strcmp(entry.option, options(choice).label));
            assert(strcmp(entry.location, 'apartment') && strcmp(entry.engineeringStatus, 'calculated'));
            assert(entry.durationMinutes == minutes && entry.startMinutes == before.timeMinutes);
            assert(entry.endMinutes == state.timeMinutes && state.timeMinutes == before.timeMinutes + minutes);

            expected = eco_event(kind, minutes, 'home');
            impacts = [entry.energyKWh entry.carbonKgCO2e];
            assert(isequal(impacts, [expected.energyKWh expected.carbonKgCO2e]));
            assert(entry.waterLitres == expected.directWaterL && entry.waterLitres == 0);
            if choice == 2
                assert(all(abs(impacts - middleImpacts(k,:)) < 1e-12));
            end
            label = sprintf('%d minutes', minutes);
            if strcmp(kind, 'microwave')
                label = sprintf('%s (%d min)', entry.option, minutes);
            end
            assert(isequal(ecomaxx_activity_feedback(entry), { ...
                [activity.name ' - ' label], ...
                sprintf('Active electricity: %.4f kWh', expected.energyKWh), ...
                sprintf('Electricity-related carbon: %.4f kg CO2e', expected.carbonKgCO2e)}));
        end
        [after, message] = ecomaxx_process_activity(state, ecomaxx_activity_result(activity, []));
        assert(isempty(message) && isequaln(after, state));
        late = state;
        late.timeMinutes = state.config.cutoff - minutes + 1;
        [after, message] = ecomaxx_process_activity(late, result);
        assert(~isempty(message) && isequaln(after, late));
    end
    disp('Timed appliance integration tests passed.');
end
