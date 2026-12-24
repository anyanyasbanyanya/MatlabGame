function config = ecomaxx_daily_config()
    % Routine slots keep their game IDs independently of engineering choices.
    projectPath = fileparts(mfilename('fullpath'));
    addpath(fullfile(projectPath, 'engineering', 'models'));
    config.development = true;
    config.deadline = 9 * 60;
    config.cutoff = 26 * 60;
    config.returnCell = [22 29];

    modes = {'Walking', 'Bus', 'Car'};
    travelMinutes = [30 20 15];
    a.breakfast = meal(-1, 'Breakfast', 'morning', 'home');
    a.outbound = fixture(-2, 'To university', 'morning', modes, travelMinutes);
    a.class = fixture(-3, 'Class', 'university', {'Attend class'}, 60);
    a.lunch = meal(-4, 'Lunch', 'university', 'campus');
    a.inbound = fixture(-5, 'To apartment', 'university', modes, travelMinutes);
    a.dinner = meal(-6, 'Dinner', 'evening', 'home');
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

function activity = fixture(id, name, phase, options, minutes)
    activity = struct('id', id, 'name', name, 'phase', phase, ...
        'options', {options}, 'minutes', minutes);
end

function activity = meal(id, name, phase, location)
    kind = lower(name);
    options = eco_options(kind, location);
    activity = fixture(id, name, phase, {options.label}, [options.durationMinutes]);
    activity.kind = kind;
    activity.choices = [options.choice];
end
