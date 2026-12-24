function test_ecomaxx_daily_routine()
    initial = ecomaxx_game_state();
    config = initial.config;
    a = config.activities;
    ids = ecomaxx_ids();
    shower = ecomaxx_activity(ids.interaction.shower);
    assert(strcmp(initial.phase, 'morning') && isnan(initial.arrivalMinutes));
    assert(numel(initial.completed) == 6 && ~any(initial.completed));
    assert(isequaln(initial, ecomaxx_finish_day(initial, false)));
    unchanged(initial, shower, []);
    unchanged(initial, a.outbound, []);
    unchanged(initial, a.breakfast, []);
    unchanged(initial, a.lunch, 1);
    unchanged(initial, a.inbound, 1);
    unchanged(initial, a.dinner, 1);
    unchanged(initial, ecomaxx_activity(ids.interaction.tv), []);

    morning = take(initial, shower, 1);
    morning = take(morning, shower, 2);
    assert(isequal(find(morning.completed), 1));
    morning = take(morning, a.breakfast, 1);
    assert(isequal(find(morning.completed), [1 2]));
    assert(strcmp(morning.activityLog(end).option, 'Cheese & tomato sandwich'));
    campus = take(morning, a.outbound, 2);
    assert(strcmp(campus.phase, 'university') && strcmp(campus.currentLocation, 'university'));
    assert(campus.arrivalMinutes == 465 && campus.timeMinutes == 465);
    assert(strcmp(campus.activityLog(end).option, 'Bus'));
    assert(strcmp(campus.activityLog(end).location, 'apartment'));
    assert(isequaln(campus.activityLog(1:3), morning.activityLog));
    assert(~campus.completed(3));
    unchanged(campus, shower, 1);
    unchanged(campus, a.outbound, 1);
    unchanged(campus, a.inbound, []);
    unchanged(campus, a.class, []);
    assert(isequaln(campus, ecomaxx_finish_day(campus, true)));

    campus = take(campus, a.class, 1);
    campus = take(campus, a.lunch, 1);
    assert(isequal(find(campus.completed), 1:4));
    home = take(campus, a.inbound, 3);
    assert(strcmp(home.phase, 'evening') && strcmp(home.currentLocation, 'apartment'));
    assert(home.completed(6) && home.timeMinutes == 555);
    assert(isequaln(home.activityLog(1:6), campus.activityLog));
    assert(strcmp(home.activityLog(end).option, 'Car'));
    assert(strcmp(home.activityLog(end).location, 'university'));
    unchanged(home, a.outbound, 1);
    unchanged(home, a.breakfast, 1);
    home = take(home, a.dinner, 1);
    assert(all(home.completed) && home.timeMinutes == 565);
    assert(isequaln(home, ecomaxx_finish_day(home, false)));
    done = ecomaxx_finish_day(home, true);
    assert(strcmp(done.phase, 'completed') && all(done.completed));
    assert(done.timeMinutes == home.timeMinutes && isequaln(done.activityLog, home.activityLog));
    lines = ecomaxx_responsibility_lines(done);
    assert(any(strcmp(lines, 'All mandatory responsibilities satisfied: Yes')));
    assert(any(strcmp(lines, 'Engineering results: In development')));
    assert(any(strcmp(lines, 'Sustainability score: In development')));
    unchanged(done, shower, 1);
    unchanged(done, a.dinner, 1);
    assert(isequaln(done, ecomaxx_finish_day(done, true)));
    for k = 3:8
        entry = done.activityLog(k);
        activity = ecomaxx_resolve_activity(config, entry.activityId);
        assert(entry.activityId < 0 && ~isempty(activity.name));
        if ismember(entry.activityId, [a.breakfast.id a.lunch.id a.dinner.id])
            assert(strcmp(entry.engineeringStatus, 'calculated'));
        else
            assert(strcmp(entry.engineeringStatus, 'developer placeholder'));
            assert(all(isnan([entry.energyKWh entry.waterLitres entry.carbonKgCO2e])));
        end
        assert(entry.startMinutes == done.activityLog(k-1).endMinutes);
    end
    assert(numel(unique([done.activityLog(3:8).activityId])) == 6);

    % Class may end after the deadline. Only arrival time matters.
    for delay = 0:1
        start = config.deadline - a.outbound.minutes(1) + delay;
        campus = take(ecomaxx_game_state(start), a.outbound, 1);
        assert(~any(campus.completed));
        campus = take(campus, a.class, 1);
        assert(campus.completed(3) == (delay == 0));
        campus = take(campus, a.lunch, 1);
        home = take(campus, a.inbound, 1);
        home = take(home, shower, 1);
        assert(~home.completed(1) && home.completed(4) && home.completed(6));
        done = ecomaxx_finish_day(home, true);
        assert(strcmp(done.phase, 'completed') && ~all(done.completed));
    end
    early = ecomaxx_finish_day(initial, true);
    assert(strcmp(early.phase, 'completed') && ~any(early.completed));

    lines = ecomaxx_responsibility_lines(early);
    assert(any(strcmp(lines, 'All mandatory responsibilities satisfied: No')));
    assert(any(strcmp(lines, 'Morning hygiene: Incomplete')));
    lines = ecomaxx_responsibility_lines(done);
    assert(any(strcmp(lines, 'Attend university on time: Failed (late)')));

    locations = ecomaxx_locations();
    cellRC = config.returnCell;
    assert(~locations.apartment.collisionMap(cellRC(1), cellRC(2)));
    nearby = ecomaxx_nearby_interactions(locations.apartment.interactionMap, ...
        cellRC(1), cellRC(2));
    assert(ismember(ids.interaction.entrance, nearby));

    custom = config;
    custom.activities.class.id = -99;
    custom.activities.class.minutes = 7;
    custom.activities.class.options = {'Test only'};
    custom.rules(3).activityId = custom.activities.class.id;
    customState = ecomaxx_game_state(420, custom);
    customState = take(customState, a.outbound, 1);
    unchanged(customState, a.class, 1);
    customState = take(customState, custom.activities.class, 1);
    assert(customState.completed(3) && customState.timeMinutes == 457);

    config.development = false;
    disabled = ecomaxx_game_state(420, config);
    unchanged(disabled, a.breakfast, 1);
    unchanged(disabled, a.outbound, 1);
    enabledShower = take(disabled, shower, 1);
    assert(enabledShower.completed(1));

    config = ecomaxx_daily_config();
    config.cutoff = 450;
    limited = ecomaxx_game_state(420, config);
    unchanged(limited, a.outbound, 1);
    campus = take(limited, a.outbound, 3);
    unchanged(campus, a.class, 1);
    unchanged(campus, a.inbound, 2);
    home = take(campus, a.inbound, 3);
    unchanged(home, shower, 1);
    done = ecomaxx_finish_day(home, true);
    assert(done.day == 1 && done.timeMinutes == config.cutoff);
    disp('Daily routine, transitions and boundary tests passed.');
end

function next = take(state, activity, choice)
    next = ecomaxx_process_activity(state, ecomaxx_activity_result(activity, choice));
    assert(numel(next.activityLog) == numel(state.activityLog) + 1);
end

function unchanged(state, activity, choice)
    next = ecomaxx_process_activity(state, ecomaxx_activity_result(activity, choice));
    assert(isequaln(next, state));
end
