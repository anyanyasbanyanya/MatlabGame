function [state, message] = ecomaxx_process_activity(state, result)
    % Consume one Task 003 result without opening dialogs or touching graphics.
    message = '';
    if strcmp(state.phase, 'completed') || isempty(result) || ~result.confirmed
        return
    end

    duration = result.durationMinutes;
    validateattributes(duration, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', 'positive'});
    duration = double(duration);
    if duration > flintmax - state.timeMinutes
        error('Ecomaxx:TimeOverflow', 'End time exceeds the exact integer range.');
    end

    config = state.config;
    a = config.activities;
    id = result.activityId;
    activity = ecomaxx_resolve_activity(config, id);
    if isempty(activity) || ~any(strcmp(activity.options, result.option) & ...
            activity.minutes == duration)
        message = 'Unknown activity or option.';
        return
    end

    status = 'pending';
    if id < 0
        if ~config.development || ~strcmp(state.phase, activity.phase)
            message = 'Developer activity unavailable in this phase.';
            return
        end
        status = 'developer placeholder';
    elseif ~ismember(state.phase, {'morning', 'evening'})
        message = 'Apartment activities require an apartment routine.';
        return
    end

    % Leave enough time for at least one route home before the cutoff.
    reserve = 0;
    if id == a.outbound.id || (strcmp(state.phase, 'university') && id ~= a.inbound.id)
        reserve = min(a.inbound.minutes);
    end
    if state.timeMinutes + duration + reserve > config.cutoff
        message = sprintf('Not enough time before %s including travel home.', ...
            ecomaxx_format_time(config.cutoff));
        return
    end

    % Commutes are atomic. Log the departure location before arrival.
    if id == a.outbound.id
        state.phase = 'outbound';
    elseif id == a.inbound.id
        state.phase = 'return';
    end

    entry.activityId = result.activityId;
    entry.option = result.option;
    entry.location = state.currentLocation;
    entry.startMinutes = state.timeMinutes;
    entry.endMinutes = entry.startMinutes + duration;
    entry.durationMinutes = duration;
    entry.engineeringStatus = status;
    entry.energyKWh = NaN;
    entry.waterLitres = NaN;
    entry.carbonKgCO2e = NaN;

    ids = ecomaxx_ids();
    switch id
        case ids.interaction.shower
            kind = 'shower';
        case ids.interaction.microwave
            kind = 'microwave';
        case ids.interaction.tv
            kind = 'tv';
        case ids.interaction.computer
            kind = 'computer';
        otherwise
            kind = '';
    end
    if ~isempty(kind)
        if ~strcmp(entry.location, 'apartment')
            message = sprintf('%s requires the apartment.', activity.name);
            return
        end
        % Each timed event takes the validated duration in minutes.
        event = eco_event(kind, duration, 'home');
        assert(isequal(event.durationMinutes, duration), 'Timed activity duration mismatch.');
        eco_check(event.energyKWh, 'electricity');
        eco_check(event.directWaterL, 'direct water');
        eco_check(event.carbonKgCO2e, 'carbon');
        entry.energyKWh = event.energyKWh;
        entry.waterLitres = event.directWaterL;
        entry.carbonKgCO2e = event.carbonKgCO2e;
        entry.engineeringStatus = 'calculated';
    end

    state.timeMinutes = entry.endMinutes;
    state.activityLog(end + 1) = entry;

    rules = config.rules;
    matched = [rules.activityId] == id & strcmp({rules.phase}, state.phase);
    onTime = state.arrivalMinutes <= config.deadline;
    state.completed = state.completed | (matched & (~[rules.requiresOnTime] | onTime));

    switch state.phase
        case 'outbound'
            state.arrivalMinutes = state.timeMinutes;
            state.currentLocation = 'university';
            state.phase = 'university';
        case 'return'
            state.currentLocation = 'apartment';
            state.phase = 'evening';
    end
end
