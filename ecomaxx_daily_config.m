function config = ecomaxx_daily_config()
    % Developer fixtures for a single playable day. No engineering estimates.
    config.development = true;
    config.deadline = 9 * 60;
    config.cutoff = 26 * 60;
    config.returnCell = [22 29];

    modes = {'Walking', 'Bus', 'Car'};
    travelMinutes = [30 20 15];
    a.breakfast = fixture(-1, 'Breakfast', 'morning', {'Have breakfast'}, 10);
    a.outbound = fixture(-2, 'To university', 'morning', modes, travelMinutes);
    a.class = fixture(-3, 'Class', 'university', {'Attend class'}, 60);
    a.lunch = fixture(-4, 'Lunch', 'university', {'Have lunch'}, 15);
    a.inbound = fixture(-5, 'To apartment', 'university', modes, travelMinutes);
    a.dinner = fixture(-6, 'Dinner', 'evening', {'Have dinner'}, 20);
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
