function [state, message] = ecomaxx_process_activity(state, result)
    % Validate a confirmed selection before changing the log or clock.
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
    [choice, message] = selectedChoice(activity, result, duration);
    if ~isempty(message)
        return
    end

    calculated = isfield(activity, 'kind') && ~isempty(activity.kind);
    if id < 0
        if (~calculated && ~config.development) || ~strcmp(state.phase, activity.phase)
            message = 'Activity unavailable in this mode or phase.';
            return
        end
        isMeal = ismember(id, [a.breakfast.id a.lunch.id a.dinner.id]);
        if (isMeal || id == a.class.id) && any([state.activityLog.activityId] == id)
            if isMeal
                message = sprintf('%s already eaten today.', activity.name);
            else
                message = 'Class already attended today.';
            end
            return
        end
    elseif ~ismember(state.phase, {'morning', 'evening'})
        message = 'Apartment activities require an apartment routine.';
        return
    end

    % Leave enough time for at least one route home before the cutoff.
    reserve = 0;
    if id == a.outbound.id || (strcmp(state.phase, 'university') && id ~= a.inbound.id)
        reserve = min(a.inbound.minutes);
    end
    endMinutes = state.timeMinutes + duration;
    if endMinutes + reserve > config.cutoff
        message = sprintf('Not enough time before %s including travel home.', ...
            ecomaxx_format_time(config.cutoff));
        return
    end

    entry.activityId = id;
    entry.option = result.option;
    entry.location = state.currentLocation;
    entry.startMinutes = state.timeMinutes;
    entry.endMinutes = endMinutes;
    entry.durationMinutes = duration;

    if calculated
        location = 'home';
        required = 'apartment';
        if ismember(id, [a.lunch.id a.class.id a.inbound.id])
            location = 'campus';
            required = 'university';
        end
        if ~strcmp(state.currentLocation, required)
            message = sprintf('%s requires the %s.', activity.name, required);
            return
        end
        event = eco_event(activity.kind, choice, location);
        assert(isequal(event.durationMinutes, duration), 'Activity duration mismatch.');
        eco_check(event.energyKWh, 'electricity');
        eco_check(event.directWaterL, 'direct water');
        eco_check(event.carbonKgCO2e, 'carbon');
        eco_check(event.lifecycleWaterL, 'lifecycle water');
        eco_check(event.foodCarbonKgCO2e, 'food carbon');
        eco_check(event.electricityCarbonKgCO2e, 'electricity carbon');
        eco_check(event.transportCarbonKgCO2e, 'transport carbon');

        entry.engineeringStatus = 'calculated';
        entry.energyKWh = event.energyKWh;
        entry.waterLitres = event.directWaterL;
        entry.carbonKgCO2e = event.carbonKgCO2e;
        entry.choice = choice;
        entry.lifecycleWaterL = event.lifecycleWaterL;
        entry.foodCarbonKgCO2e = event.foodCarbonKgCO2e;
        entry.electricityCarbonKgCO2e = event.electricityCarbonKgCO2e;
        entry.transportCarbonKgCO2e = event.transportCarbonKgCO2e;
    else
        if id < 0
            entry.engineeringStatus = 'developer placeholder';
        else
            entry.engineeringStatus = 'pending';
        end
        entry.energyKWh = NaN;
        entry.waterLitres = NaN;
        entry.carbonKgCO2e = NaN;
        entry.choice = [];
        entry.lifecycleWaterL = NaN;
        entry.foodCarbonKgCO2e = NaN;
        entry.electricityCarbonKgCO2e = NaN;
        entry.transportCarbonKgCO2e = NaN;
    end

    if ~isfield(state.activityLog, 'transportCarbonKgCO2e')
        state.activityLog = upgradeLog(state.activityLog, entry);
    end
    state.activityLog(end + 1) = entry;
    state.timeMinutes = endMinutes;

    % Match commute responsibilities against travel, before switching location.
    rulePhase = state.phase;
    if id == a.outbound.id
        rulePhase = 'outbound';
    elseif id == a.inbound.id
        rulePhase = 'return';
    end

    rules = config.rules;
    matched = [rules.activityId] == id & strcmp({rules.phase}, rulePhase);
    onTime = state.arrivalMinutes <= config.deadline;
    state.completed = state.completed | (matched & (~[rules.requiresOnTime] | onTime));

    switch rulePhase
        case 'outbound'
            state.arrivalMinutes = state.timeMinutes;
            state.currentLocation = 'university';
            state.phase = 'university';
        case 'return'
            state.currentLocation = 'apartment';
            state.phase = 'evening';
    end
end

function [choice, message] = selectedChoice(activity, result, duration)
    choice = [];
    message = 'Unknown activity or option.';
    if isempty(activity)
        return
    end
    selected = strcmp(activity.options, result.option) & activity.minutes == duration;
    if nnz(selected) ~= 1
        return
    end
    if isfield(activity, 'choices') && ~isempty(activity.choices)
        choice = activity.choices(:, selected).';
    end
    if isfield(result, 'choice')
        if ~isnumeric(result.choice) || isempty(choice) || ~isequal(choice, result.choice)
            return
        end
    elseif numel(choice) > 1
        message = 'Missing drink and fill choice.';
        return
    end
    message = '';
end

function log = upgradeLog(log, entry)
    % Early calculated rows covered only water fixtures and electric appliances.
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
