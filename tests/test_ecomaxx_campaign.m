function test_ecomaxx_campaign()
    campaign = ecomaxx_campaign_state('new', true);
    days = campaign.days;
    names = {'A Sustainable Start', 'Every Drop Counts', 'Powering Down', ...
        'The Green Commute', 'Smart Living', 'Finding Balance', 'The Final Challenge'};
    themes = {'Introduction', 'Water conservation', 'Electricity conservation', ...
        'Transportation emissions', 'Appliance efficiency', 'Combined objectives', ...
        'Overall sustainability'};
    assert(isequal([days.number], 1:7) && isequal({days.name}, names));
    assert(isequal({days.theme}, themes) && all([days.startMinutes] == 420));
    assert(all(arrayfun(@(day) isequal(day.config, ecomaxx_daily_config()), days)));
    assert(isequal(find(campaign.unlocked), 1) && ~any(campaign.completed));
    assert(~any(campaign.attemptCounts) && isempty(campaign.history));
    assert(campaign.developerMode && ~campaign.developerCompleted);
    normal = ecomaxx_campaign_state('new',false);
    for n = 1:7
        if n > 1, assertRejected(normal,n,'Ecomaxx:LockedDay'); end
        [direct,daily] = ecomaxx_campaign_state('start',campaign,n);
        assertFresh(daily,days(n));
        assert(~any(direct.completed) && isempty(direct.history));
        assert(isequal(direct.attemptCounts,double((1:7) == n)));
        assert(isequal(find(direct.unlocked),1) && ~direct.developerCompleted);
        abandoned = ecomaxx_campaign_state('abandon',direct,daily.attemptId);
        assert(isempty(abandoned.history) && abandoned.attemptCounts(n) == 1);
    end
    % Day 7 alone cannot earn a weekly result, even after a successful retry.
    [direct,failed] = ecomaxx_campaign_state('finish',direct,ecomaxx_finish_day(daily,true));
    assert(~failed.evaluation.passed && ~failed.developerPassed && ~any(direct.completed));
    assert(navigate(direct,failed,{'Retry Day'},0) == 7);
    [direct,daily] = ecomaxx_campaign_state('start',direct,7);
    [direct,success] = ecomaxx_campaign_state('finish',direct,ecomaxx_finish_day(playRoutine(daily),true));
    assert(isequal(find(direct.completed),7) && ~direct.developerCompleted);
    assert(isequal([direct.history.attemptId],[1 2]) && direct.attemptCounts(7) == 2);
    assert(navigate(direct,success,{'Replay Day'},0) == 7);
    report = ecomaxx_campaign_report(direct.history);
    assert(~report.completed && isnan(report.score) && isempty(report.weeklyTotals));

    % An early finish is recorded once without earning an unlock.
    [campaign, daily] = ecomaxx_campaign_state('start', campaign, 1);
    assertFresh(daily, days(1));
    assertRejected(campaign, 1, 'Ecomaxx:ActiveAttempt');
    [unchanged, premature] = ecomaxx_campaign_state('finish', campaign, daily);
    assert(isequaln(unchanged, campaign) && isempty(premature));
    early = ecomaxx_finish_day(daily, true);
    [campaign, failed] = ecomaxx_campaign_state('finish', campaign, early);
    assert(~failed.mandatorySatisfied && ~failed.developerPassed);
    assert(failed.finalMinutes == 420 && isempty(failed.activityLog));
    assert(~any([failed.responsibilities.completed]));
    assert(isequal(find(campaign.unlocked), 1) && ~any(campaign.completed));
    assert(isscalar(campaign.history) && campaign.attemptCounts(1) == 1);
    [unchanged, duplicate] = ecomaxx_campaign_state('finish', campaign, early);
    assert(isequaln(unchanged, campaign) && isempty(duplicate));

    % Abandon a day with a complete routine and verify stale results are ignored.
    [campaign, daily] = ecomaxx_campaign_state('start', campaign, 1);
    assertFresh(daily, days(1));
    abandoned = ecomaxx_finish_day(playRoutine(daily), true);
    campaign = ecomaxx_campaign_state('abandon', campaign, daily.attemptId);
    assert(isempty(campaign.activeAttempt) && isscalar(campaign.history));
    assert(campaign.attemptCounts(1) == 2 && isequal(find(campaign.unlocked), 1));

    % Complete all seven days by playing the actual Task 005 routine each time.
    selectedDay = 1;
    for n = 1:numel(days)
        assert(selectedDay == n);
        [campaign, daily] = ecomaxx_campaign_state('start', campaign, selectedDay);
        assertFresh(daily, days(n));
        if n == 1
            [unchanged, stale] = ecomaxx_campaign_state('finish', campaign, abandoned);
            assert(isequaln(unchanged, campaign) && isempty(stale));
            unchanged = ecomaxx_campaign_state('abandon', campaign, abandoned.attemptId);
            assert(isequaln(unchanged, campaign));
        end
        done = ecomaxx_finish_day(playRoutine(daily), true);
        [campaign, attempt] = ecomaxx_campaign_state('finish', campaign, done);
        assert(attempt.developerMode && attempt.developerPassed && attempt.mandatorySatisfied);
        assert(attempt.day == n && attempt.finalMinutes == 570 && done.timeMinutes == 570);
        assert(isequaln(attempt.activityLog, done.activityLog) && numel(attempt.activityLog) == 7);
        shower = attempt.activityLog(1);
        expected = eco_event('shower', 5, 'home');
        assert(isequal([shower.energyKWh shower.waterLitres shower.carbonKgCO2e], ...
            [expected.energyKWh expected.directWaterL expected.carbonKgCO2e]));
        meals = attempt.activityLog([2 5 7]);
        assert(isequal([meals.choice], [1 1 1]) && all(isfinite([meals.foodCarbonKgCO2e])));
        fixtures = attempt.activityLog([3 4 6]);
        assert(isequal([fixtures.choice], [2 0 3]));
        assert(all(abs([fixtures.transportCarbonKgCO2e] - [0.260 0 0]) < 1e-12));
        assert(all([fixtures.electricityCarbonKgCO2e] == 0));
        assert(isequal({attempt.responsibilities.label}, {done.config.rules.label}));
        assert(all([attempt.responsibilities.completed]));
        assert(attempt.evaluation.passed && isfinite(attempt.sustainabilityScore));
        if n < numel(days)
            selectedDay = navigate(campaign, attempt, {'Next Day'}, 0);
        else
            assert(navigate(campaign, attempt, {'Next Day'}, 0) == 0);
            assert(navigate(campaign, attempt, {'Weekly Report', 'Weekly Report', 'Replay Day'}, 2) == 7);
        end
        assert(navigate(campaign, attempt, {''}, 0) == 0);
        assert(navigate(campaign, attempt, {'Campaign Menu'}, 0) == 0);
        assert(isequal(find(campaign.unlocked), 1:min(n+1, 7)));
        assert(isequal(find(campaign.completed), 1:n));
        assert(campaign.developerCompleted == (n == 7));
    end
    assertRejected(campaign, 8, '');
    assert(isequal(campaign.attemptCounts, [3 1 1 1 1 1 1]));
    assert(isequal([campaign.history.attemptId], [1 3:9]));
    assert(isequal([campaign.history.day], [1 1:7]));
    previousHistory = campaign.history;

    % Failed and successful replays both preserve completed progress and history.
    [campaign, daily] = ecomaxx_campaign_state('start', campaign, 1);
    assertFresh(daily, days(1));
    [campaign, failed] = ecomaxx_campaign_state('finish', campaign, ...
        ecomaxx_finish_day(daily, true));
    assert(navigate(campaign, failed, {'Next Day'}, 0) == 0);
    retryDay = navigate(campaign, failed, {'Retry Day'}, 0);
    [retryCampaign, retry] = ecomaxx_campaign_state('start', campaign, retryDay);
    assertFresh(retry, days(1));
    assert(isequaln(retryCampaign.history, campaign.history));
    [branch, second] = ecomaxx_campaign_state('start', campaign, 2);
    [branch, success] = ecomaxx_campaign_state('finish', branch, ...
        ecomaxx_finish_day(playRoutine(second), true));
    assert(navigate(branch, success, {'Next Day'}, 0) == 3);
    assert(navigate(branch, success, {'Replay Day'}, 0) == 2);
    assert(~failed.developerPassed && all(campaign.completed) && all(campaign.unlocked));
    [campaign, daily] = ecomaxx_campaign_state('start', campaign, 7);
    [campaign, replay] = ecomaxx_campaign_state('finish', campaign, ...
        ecomaxx_finish_day(playRoutine(daily), true));
    assert(replay.developerPassed && all(campaign.completed) && all(campaign.unlocked));
    assert(campaign.developerCompleted && campaign.attemptCounts(1) == 4);
    assert(campaign.attemptCounts(7) == 2 && numel(campaign.history) == 10);
    assert(isequaln(previousHistory, campaign.history(1:numel(previousHistory))));

    % Override one selected day's schedule and verify the retry reuses it.
    campaign.days(2).startMinutes = 430;
    campaign.days(2).config.deadline = 470;
    campaign.days(2).config.rules(3).label = 'Custom class';
    [campaign, daily] = ecomaxx_campaign_state('start', campaign, 2);
    assertFresh(daily, campaign.days(2));
    daily = take(daily, daily.config.activities.outbound, 2);
    daily = take(daily, daily.config.activities.class, 1);
    assert(daily.completed(3) && daily.timeMinutes == 510);
    campaign = ecomaxx_campaign_state('abandon', campaign, daily.attemptId);
    [campaign, daily] = ecomaxx_campaign_state('start', campaign, 2);
    assertFresh(daily, campaign.days(2));

    % Even satisfying every rule in production cannot substitute for evaluation.
    production = ecomaxx_campaign_state('new', false);
    production.days(1).config.rules = production.days(1).config.rules(1);
    [production, daily] = ecomaxx_campaign_state('start', production, 1);
    assert(~daily.config.development);
    ids = ecomaxx_ids();
    daily = take(daily, ecomaxx_activity(ids.interaction.shower), 1);
    [production, attempt] = ecomaxx_campaign_state('finish', production, ...
        ecomaxx_finish_day(daily, true));
    assert(attempt.mandatorySatisfied && ~attempt.developerPassed && ~attempt.developerMode);
    assert(~attempt.evaluation.passed && ~attempt.footprint.requiredActionsPresent);
    assert(~any(production.completed) && isequal(find(production.unlocked), 1));
    assert(~production.developerCompleted && isscalar(production.history));
    disp('Campaign progression, retries and attempt history tests passed.');
end

function assertFresh(daily, definition)
    assert(daily.day == definition.number && daily.timeMinutes == definition.startMinutes);
    assert(strcmp(daily.phase, 'morning') && strcmp(daily.currentLocation, 'apartment'));
    assert(isnan(daily.arrivalMinutes) && isempty(daily.activityLog));
    assert(isequal(daily.config, definition.config));
    assert(numel(daily.completed) == numel(definition.config.rules) && ~any(daily.completed));
end

function done = playRoutine(daily)
    ids = ecomaxx_ids();
    a = daily.config.activities;
    daily = take(daily, ecomaxx_activity(ids.interaction.shower), 1);
    daily = take(daily, a.breakfast, 1);
    daily = take(daily, a.outbound, 2);
    daily = take(daily, a.class, 1);
    daily = take(daily, a.lunch, 1);
    daily = take(daily, a.inbound, 1);
    done = take(daily, a.dinner, 1);
end

function daily = take(daily, activity, choice)
    [daily, message] = ecomaxx_process_activity(daily, ecomaxx_activity_result(activity, choice));
    assert(isempty(message));
end

function assertRejected(campaign, day, identifier)
    try
        ecomaxx_campaign_state('start', campaign, day);
    catch exception
        assert(isempty(identifier) || strcmp(exception.identifier, identifier));
        return
    end
    error('Ecomaxx:TestFailed', 'Day %d should have been rejected.', day);
end

function day = navigate(campaign, attempt, responses, expectedReports)
    calls = 0;
    reports = 0;
    day = ecomaxx_completion_day(campaign, attempt, @choose, @report);
    assert(calls == numel(responses) && reports == expectedReports);

    function response = choose(buttons)
        if ~attempt.evaluation.passed
            expected = {'Retry Day', 'Campaign Menu'};
        elseif attempt.day == numel(campaign.days)
            expected = {'Replay Day', 'Campaign Menu'};
            if all(campaign.completed), expected = [{'Weekly Report'}, expected]; end
        else
            expected = {'Next Day', 'Replay Day', 'Campaign Menu'};
        end
        assert(isequal(buttons, expected));
        calls = calls + 1;
        response = responses{calls};
    end

    function report()
        reports = reports + 1;
    end
end
