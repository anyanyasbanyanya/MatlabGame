function state = ecomaxx_process_activity(state, result)
    % Consume one Task 003 result without opening dialogs or touching graphics.
    if isempty(result) || ~result.confirmed
        return
    end

    duration = result.durationMinutes;
    validateattributes(duration, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', 'positive'});
    duration = double(duration);
    if duration > flintmax - state.timeMinutes
        error('Ecomaxx:TimeOverflow', 'End time exceeds the exact integer range.');
    end

    entry.activityId = result.activityId;
    entry.option = result.option;
    entry.location = state.currentLocation;
    entry.startMinutes = state.timeMinutes;
    entry.endMinutes = entry.startMinutes + duration;
    entry.durationMinutes = duration;
    entry.engineeringStatus = 'pending';
    entry.energyKWh = NaN;
    entry.waterLitres = NaN;
    entry.carbonKgCO2e = NaN;

    state.timeMinutes = entry.endMinutes;
    state.activityLog(end + 1) = entry;
end
