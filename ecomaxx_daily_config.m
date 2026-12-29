function config = ecomaxx_daily_config()
    % Routine slots keep their game IDs independently of engineering choices.
    if ~isdeployed
        projectPath = fileparts(mfilename('fullpath'));
        addpath(fullfile(projectPath, 'engineering', 'models'));
    end
    config.development = true;
    config.deadline = 9 * 60;
    config.cutoff = 26 * 60;
    config.returnCell = [22 29];

    a.breakfast = routine(-1, 'Breakfast', 'morning', 'breakfast', 'home');
    a.outbound = routine(-2, 'To university', 'morning', 'commute_out', 'home');
    a.class = routine(-3, 'Class', 'university', 'class', 'campus');
    a.lunch = routine(-4, 'Lunch', 'university', 'lunch', 'campus');
    a.inbound = routine(-5, 'To apartment', 'university', 'commute_return', 'campus');
    a.dinner = routine(-6, 'Dinner', 'evening', 'dinner', 'home');
    config.activities = a;

    ids = ecomaxx_ids();
    config.rules = struct( ...
        'label', {'Morning hygiene', 'Have breakfast', 'Attend university on time', ...
                  'Have lunch', 'Have dinner', 'Return home'}, ...
        'phase', {'morning', 'morning', 'university', 'university', 'evening', 'return'}, ...
        'activityId', {ids.interaction.shower, a.breakfast.id, a.class.id, ...
                       a.lunch.id, a.dinner.id, a.inbound.id}, ...
        'requiresOnTime', {false, false, true, false, false, false});
end

function activity = routine(id, name, phase, kind, location)
    options = eco_options(kind, location);
    if ismember(kind, {'commute_out', 'commute_return'})
        % Keep the entrance menu order: Walking (3), Bus (2), Car (1).
        [found, indices] = ismember([3 2 1], [options.choice]);
        assert(all(found), 'Missing engineering transport option.');
        options = options(indices);
    end
    activity = struct('id', id, 'name', name, 'phase', phase, ...
        'options', {{options.label}}, 'minutes', [options.durationMinutes], ...
        'kind', kind, 'choices', [options.choice]);
end
