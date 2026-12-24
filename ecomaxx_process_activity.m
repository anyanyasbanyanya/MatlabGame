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
    if isempty(activity)
        message = 'Unknown activity or option.';
        return
    end
    selected = strcmp(activity.options, result.option) & activity.minutes == duration;
    if nnz(selected) ~= 1
        message = 'Unknown activity or option.';
        return
    end
    choice = [];
    if isfield(activity, 'choices') && ~isempty(activity.choices)
        choice = activity.choices(:, selected).';
    end
    if isfield(result, 'choice')
        if ~isnumeric(result.choice) || isempty(choice) || ~isequal(choice, result.choice)
            message = 'Unknown activity or option.';
            return
        end
    elseif numel(choice) > 1
        message = 'Missing drink and fill choice.';
        return
    end

    calculated = isfield(activity, 'kind') && ~isempty(activity.kind);
    isMeal = ismember(id, [a.breakfast.id a.lunch.id a.dinner.id]);
    status = 'pending';
    if id < 0
        if (~calculated && ~config.development) || ~strcmp(state.phase, activity.phase)
            message = 'Activity unavailable in this mode or phase.';
            return
        end
        if isMeal && any([state.activityLog.activityId] == id)
            message = sprintf('%s already eaten today.', activity.name);
            return
        end
        if id == a.class.id && any([state.activityLog.activityId] == id)
            message = 'Class already attended today.';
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

    entry.choice = [];
    entry.lifecycleWaterL = NaN;
    entry.foodCarbonKgCO2e = NaN;
    entry.electricityCarbonKgCO2e = NaN;
    entry.transportCarbonKgCO2e = NaN;
    if calculated
        location = 'home';
        required = 'apartment';
        if ismember(id, [a.lunch.id a.class.id a.inbound.id])
            location = 'campus';
            required = 'university';
        end
        if ~strcmp(entry.location, required)
            message = sprintf('%s requires the %s.', activity.name, required);
            return
        end
        entry.choice = choice;
        event = eco_event(activity.kind, entry.choice, location);
        assert(isequal(event.durationMinutes, duration), 'Activity duration mismatch.');
        eco_check(event.energyKWh, 'electricity');
        eco_check(event.directWaterL, 'direct water');
        eco_check(event.carbonKgCO2e, 'carbon');
        eco_check(event.lifecycleWaterL, 'lifecycle water');
        eco_check(event.foodCarbonKgCO2e, 'food carbon');
        eco_check(event.electricityCarbonKgCO2e, 'electricity carbon');
        eco_check(event.transportCarbonKgCO2e, 'transport carbon');
        entry.transportCarbonKgCO2e = event.transportCarbonKgCO2e;
        entry.lifecycleWaterL = event.lifecycleWaterL;
        entry.foodCarbonKgCO2e = event.foodCarbonKgCO2e;
        entry.electricityCarbonKgCO2e = event.electricityCarbonKgCO2e;
        entry.energyKWh = event.energyKWh;
        entry.waterLitres = event.directWaterL;
        entry.carbonKgCO2e = event.carbonKgCO2e;
        entry.engineeringStatus = 'calculated';
    end

    state.timeMinutes = entry.endMinutes;
    if ~isfield(state.activityLog, 'transportCarbonKgCO2e')
        state.activityLog = upgradeLog(state.activityLog, entry);
    end
    state.activityLog(end + 1) = entry;

    % Commutes are atomic. Log the departure location before arrival.
    if id == a.outbound.id
        state.phase = 'outbound';
    elseif id == a.inbound.id
        state.phase = 'return';
    end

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

function log = upgradeLog(log, entry)
    % Task 004 calculated only water fixtures and electric appliances.
    if isempty(log)
        log = entry([]);
        return
    end
    predatesChoices = ~isfield(log, 'choice');
    predatesMeals = ~isfield(log, 'lifecycleWaterL');
    for k = 1:numel(log)
        component = NaN;
        if strcmp(log(k).engineeringStatus, 'calculated')
            component = 0;
        end
        if predatesChoices
            log(k).choice = [];
        end
        if predatesMeals
            log(k).lifecycleWaterL = component;
            log(k).foodCarbonKgCO2e = component;
            log(k).electricityCarbonKgCO2e = log(k).carbonKgCO2e;
        end
        log(k).transportCarbonKgCO2e = component;
    end
end
