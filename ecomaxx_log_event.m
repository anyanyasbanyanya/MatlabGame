function [event, activity] = ecomaxx_log_event(row, config)
    % Decode the choice at confirmation. Duration alone cannot identify a recipe.
    event = [];
    activity = [];
    if ~isfield(row, 'activityId') || ~isnumeric(row.activityId) || ...
            ~isscalar(row.activityId) || ~isreal(row.activityId) || ~isfinite(row.activityId)
        return
    end
    activity = ecomaxx_resolve_activity(config, row.activityId);
    if isempty(activity) || ~isfield(activity, 'kind') || isempty(activity.kind) || ...
            ~all(isfield(row, {'choice','location','durationMinutes'}))
        return
    end
    if strcmp(row.location, 'apartment')
        location = 'home';
    elseif strcmp(row.location, 'university')
        location = 'campus';
    else
        return
    end
    if ~isnumeric(row.choice) || ~isrow(row.choice) || isempty(row.choice) || ...
            numel(row.choice) ~= size(activity.choices, 1)
        return
    end
    selected = all(activity.choices == row.choice.', 1);
    if nnz(selected) ~= 1 || ~isequal(row.durationMinutes, activity.minutes(selected))
        return
    end
    event = struct('kind', activity.kind, 'choice', row.choice, ...
        'location', location, 'durationMinutes', row.durationMinutes);
end
