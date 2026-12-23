function test_ecomaxx_shower()
    state = ecomaxx_game_state();
    shower = ecomaxx_activity(4);
    durations = [5 10 20];
    for choice = 1:3
        minutes = durations(choice);
        before = state;
        result = ecomaxx_activity_result(shower, choice);
        [state, message] = ecomaxx_process_activity(state, result);
        assert(isempty(message) && numel(state.activityLog) == numel(before.activityLog) + 1);
        assert(isequaln(state.activityLog(1:end-1), before.activityLog) || choice == 1);
        entry = state.activityLog(end);
        assert(entry.startMinutes == before.timeMinutes && entry.endMinutes == state.timeMinutes);
        assert(entry.durationMinutes == minutes && state.timeMinutes == before.timeMinutes + minutes);
        assert(strcmp(entry.location, 'apartment') && strcmp(entry.engineeringStatus, 'calculated'));
        expected = eco_event('shower', minutes, 'home');
        impacts = [entry.waterLitres entry.energyKWh entry.carbonKgCO2e];
        assert(isequal(impacts, [expected.directWaterL expected.energyKWh expected.carbonKgCO2e]));
        independent = [39.5 0.9185944444 0.4592972222] * (minutes / 5);
        assert(all(abs(impacts - independent) < 1e-9));
        assert(isequal(ecomaxx_activity_feedback(entry), { ...
            sprintf('One shower - %s (%d min)', shower.options{choice}, minutes), ...
            sprintf('Direct water: %.1f L', independent(1)), ...
            sprintf('Heating electricity: %.4f kWh', independent(2)), ...
            sprintf('Electricity-related carbon: %.4f kg CO2e', independent(3))}));
    end

    [after, message] = ecomaxx_process_activity(state, ecomaxx_activity_result(shower, []));
    assert(isempty(message) && isequaln(after, state));
    state.timeMinutes = state.config.cutoff - 4;
    [after, message] = ecomaxx_process_activity(state, ecomaxx_activity_result(shower, 1));
    assert(~isempty(message) && isequaln(after, state));
    disp('Live shower integration tests passed.');
end
