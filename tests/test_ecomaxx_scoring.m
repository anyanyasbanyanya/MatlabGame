function test_ecomaxx_scoring()
    for developer = [false true]
        c = ecomaxx_campaign_state('new',developer);
        [c,state] = ecomaxx_campaign_state('start',c,1);
        done = ecomaxx_finish_day(ecomaxx_test_route(state),true);
        [c,a] = ecomaxx_campaign_state('finish',c,done);
        assert(a.evaluation.score == 100 && a.evaluation.passed && a.evaluation.star);
        assert(c.unlocked(2) && strcmp(a.evaluation.rank,'Gold'));
        assert(~any(strcmp(ecomaxx_score_lines(a),'Next time')));
    end

    checkDashboard(a);
    checkPenalties(c);
    checkProfiles();
    c = ecomaxx_report_history();
    checkAdvice(c.history(1),c.days(1).config);
    r = ecomaxx_campaign_report(c.history);
    assert(r.completed && strcmp(r.rank,'Silver') && r.starCount == 4);
    assert(isequal(r.attemptIds,[3 7 8 9 10 11 12]));
    assert(isequal(r.stars,logical([1 0 1 0 1 0 1])));
    assert(isequal(r.ranks,{'Gold','Bronze','Gold','Bronze','Gold','Bronze','Gold'}));
    assert(all(abs(r.bestScores-[100 70 100 70 100 70 100]) < 1e-8));
    assert(abs(r.score-610/7) < 1e-8);
    t = r.weeklyTotals;
    actual = [t.energyKWh t.directWaterL t.lifecycleWaterL t.carbonKgCO2e ...
        t.electricityCarbonKgCO2e t.foodCarbonKgCO2e t.transportCarbonKgCO2e];
    expected = [28.39832585012087 793.5681081081082 7981.5 35.059362925060434 ...
        14.199162925060435 19.3002 1.56];
    assert(t.days == 7 && t.dataComplete && all(abs(actual-expected) < 1e-8));
    weekly = ecomaxx_dashboard_data(r);
    profiles = eco_reference();
    typical = profiles(2);
    benchmark = 7 * [typical.energyKWh typical.directWaterL typical.lifecycleWaterL typical.carbonKgCO2e];
    assert(isequal(weekly.typical,benchmark) && isequal(weekly.values,actual(1:4)));
    assert(isequal(weekly.fractions,actual(1:4)./benchmark) && ~any(weekly.above));
    assert(strcmp(weekly.score,'87.14 / 100') && weekly.fraction == r.score/100);
    above = r;
    above.weeklyTotals.energyKWh = 1.1 * benchmark(1);
    weekly = ecomaxx_dashboard_data(above);
    assert(weekly.above(1) && weekly.fractions(1) == 1 && weekly.values(1) > benchmark(1));
    assert(isequaln(r,ecomaxx_campaign_report(c.history)));
    partial = ecomaxx_campaign_report(c.history(1:end-1));
    assert(~partial.completed && isempty(partial.weeklyTotals) && isnan(partial.score));

    weekly = ecomaxx_dashboard_data(partial);
    assert(strcmp(weekly.score,'Pending') && isnan(weekly.fraction));
    assert(all(isnan(weekly.fractions)) && all(isnan(weekly.typical)));
    before = c;
    charts = ecomaxx_chart_data(c.history,r);
    assert(isequal(charts(:,5),r.bestScores(:)));
    for day = 1:7
        attempt = c.history([c.history.attemptId] == r.attemptIds(day));
        guide = ecomaxx_daily_guide(attempt);
        assert(isequal(charts(day,1:4),guide.values));
        view = ecomaxx_dashboard_data(attempt,guide);
        assert(strcmp(view.description,attempt.evaluation.targetDescription));
        [lines,comparisons] = ecomaxx_score_lines(attempt);
        assert(all(ismember(comparisons,lines)));
        if day == 6
            assert(numel(comparisons) == 3 && all(view.fractions == 1) && ~any(view.above));
            assert(all(strncmp(comparisons,{'Electricity','Direct water','Transport carbon'},10)));
        else
            assert(isscalar(comparisons) && strncmp(comparisons{1},'Actual:',7));
        end
    end
    pending = ecomaxx_chart_data(c.history(1:end-1),partial);
    assert(isequal(pending(1:6,:),charts(1:6,:)) && all(isnan(pending(7,:))));
    assert(isequaln(c,before));

    % Old progress flags and scores are insufficient without the evaluation.
    c.history = rmfield(c.history,{'evaluation','footprint'});
    c = ecomaxx_campaign_state('progress',c);
    assert(~any(c.completed) && isequal(find(c.unlocked),1));
    [c,state] = ecomaxx_campaign_state('start',c,1);
    [c,a] = ecomaxx_campaign_state('finish',c,ecomaxx_finish_day(ecomaxx_test_route(state),true));
    assert(isempty(c.history(1).evaluation) && c.unlocked(2) && a.attemptId == 13);

    checkBoundaries(a);
    disp('Campaign scoring, normal route, replay selection and weekly totals passed.');
end

function checkDashboard(a)
    guide = ecomaxx_daily_guide(a);
    view = ecomaxx_dashboard_data(a,guide);
    assert(strcmp(view.score,'100 / 100') && view.fraction == 1);
    assert(strcmp(view.outcome,'Passed') && strcmp(view.rank,'Gold   |   Star earned'));
    assert(strcmp(view.penalty,'0%') && ~view.incomplete);
    guide.values = view.typical .* [0 .5 1 1.1];
    a.evaluation.score = 87.424;
    view = ecomaxx_dashboard_data(a,guide);
    assert(strcmp(view.score,'87.42 / 100') && view.fraction == a.evaluation.score/100);
    assert(isequal(view.fractions,[0 .5 1 1]) && isequal(view.above,logical([0 0 0 1])));

    guide.values(1:2) = [Inf NaN];
    a.evaluation = eco_score(a.footprint,1,true);
    view = ecomaxx_dashboard_data(a,guide);
    assert(all(isnan(view.fractions(1:2))) && ~any(view.above(1:2)));
    assert(strcmp(view.penalty,'Unavailable'));
    a.footprint = struct('dataComplete',false);
    a.evaluation = eco_score(a.footprint,1,true,0);
    view = ecomaxx_dashboard_data(a,ecomaxx_daily_guide(a));
    assert(strcmp(view.target,'Target unavailable') && isnan(view.fraction));
    assert(strcmp(view.environmental,'Unavailable') && strcmp(view.penalty,'Unavailable'));
    a = rmfield(a,{'evaluation','footprint'});
    view = ecomaxx_dashboard_data(a,ecomaxx_daily_guide(a));
    assert(strcmp(view.score,'Unavailable') && all(isnan(view.fractions)));
end

function checkPenalties(c)
    % Replay a successful day and go straight to bed.
    [c,state] = ecomaxx_campaign_state('start',c,1);
    [replay,a] = ecomaxx_campaign_state('finish',c,ecomaxx_finish_day(state,true));
    s = a.evaluation;
    assert(s.environmentalScore == 100 && s.missingCount == 6);
    assert(abs(s.responsibilityPenalty-0.9) < 1e-9 && abs(a.sustainabilityScore-10) < 1e-9);
    assert(~s.passed && ~s.star && ~s.targetMet && strcmp(s.rank,'Below passing score'));
    view = ecomaxx_dashboard_data(a,ecomaxx_daily_guide(a));
    assert(view.incomplete && view.actionsMissing && strcmp(view.penalty,'-90%'));
    assert(strcmp(view.outcome,'Retry') && strcmp(view.environmental,'100 / 100'));
    report = ecomaxx_campaign_report(replay.history);
    assert(report.bestAttemptIndex(1) == 1 && report.bestScores(1) == 100);
    lines = ecomaxx_score_lines(a);
    assert(all(ismember({'Environmental score: 100 / 100','Incomplete responsibilities: 6', ...
        'Responsibility penalty: 90%','Final score: 10 / 100','Rank: Below passing score'},lines)));
    for k = 1:5
        assert(any(strcmp(lines,[s.categoryNames{k} ': 100 / 100'])));
    end

    % Hold the footprint and required actions constant while varying the flags.
    routine = ecomaxx_test_route(state);
    ids = ecomaxx_ids();
    expected = [100 85 70 55 40 25 10];
    for missing = 0:6
        routine.completed(1:missing) = false;
        before = routine;
        for choice = {'Continue playing', '', 'End day'}
            [result,finish] = ecomaxx_interact(ids.interaction.bed,routine,[],@confirm);
            assert(isempty(result) && finish == strcmp(choice{1},'End day'));
            done = ecomaxx_finish_day(routine,finish);
            if ~finish, assert(isequaln(done,before)); end
        end
        [~,a] = ecomaxx_campaign_state('finish',c,done);
        s = a.evaluation;
        assert(s.missingCount == missing && s.environmentalScore == 100);
        assert(abs(s.score-expected(missing+1)) < 1e-9);
        assert(s.targetMet == (missing <= 2) && s.passed == (missing == 0));
        assert(s.star == s.passed && all(s.categoryScores == 100));
    end
    d = a.footprint;
    legacy = eco_score(d,1,false);
    assert(isnan(legacy.missingCount) && legacy.score == 100 && ~legacy.passed);
    for day = 2:7
        s = eco_score(d,day,false,3);
        assert(s.targetMet == (day ~= 7) && ~s.passed);
    end
    d.requiredActionsPresent = false;
    s = eco_score(d,1,true,0);
    assert(~s.passed && ~s.star && s.score == 100 && s.responsibilityPenalty == 0);
    d.directWaterL = NaN;
    s = eco_score(d,1,false,2);
    assert(~s.dataValid && isnan(s.environmentalScore) && isnan(s.score));

    function answer = confirm(prompt,~,first,last,default)
        assert(strcmp(first,'Continue playing') && strcmp(last,'End day') && strcmp(default,first));
        if missing == 0
            assert(strcmp(prompt,'End the day now?'));
        else
            parts = strsplit(prompt, newline);
            assert(strcmp(parts{2},sprintf('Incomplete responsibilities: %d',missing)));
            assert(strcmp(parts{3},sprintf('Your environmental score will drop by %d%%.', ...
                100-expected(missing+1))));
            assert(strcmp(parts{4},'You will not pass the day.'));
        end
        answer = choice{1};
    end
end

function checkAdvice(a,config)
    % Every model counterfactual for the high route has a playable destination.
    ids = ecomaxx_ids();
    i = ids.interaction;
    acts = config.activities;
    tips = eco_feedback(a.footprint);
    for tip = tips
        switch tip.trigger
            case 'shower'
                activity = ecomaxx_activity(i.shower); choice = 5;
            case 'kettle'
                activity = ecomaxx_activity(i.kettle); choice = [1 1];
            case 'dishwashing'
                activity = ecomaxx_activity(i.kitchenSink); choice = 1;
            case 'commute_out'
                activity = acts.outbound; choice = 3;
            case 'commute_return'
                activity = acts.inbound; choice = 3;
            case {'tv','computer'}
                activity = ecomaxx_activity(i.(tip.trigger)); choice = 30;
            case {'breakfast','lunch','dinner'}
                activity = acts.(tip.trigger); choice = 3;
            otherwise
                error('Unverified feedback action %s',tip.trigger);
        end
        assert(any(all(activity.choices == choice.',1)));
    end
    lines = ecomaxx_score_lines(a);
    assert(any(strcmp(lines,'Next time')) && nnz(strncmp(lines,'Savings per action',18)) == 2);
    assert(any(~cellfun('isempty',strfind(lines,'118.5 L direct water'))));
    assert(any(~cellfun('isempty',strfind(lines,'0.425 kg CO2e'))));
end

function checkProfiles()
    c = ecomaxx_campaign_state('new',false);
    [~,profiles] = eco_reference();
    scores = [100 70 0];
    for day = 1:7
        for profile = [3 2 1]
            [branch,a] = ecomaxx_finish_profile(c,day,profiles{profile});
            success = profile == 1 || (profile == 2 && day < 7);
            assert(a.mandatorySatisfied && a.footprint.requiredActionsPresent);
            assert(abs(a.evaluation.score-scores(profile)) < 1e-8);
            assert(a.evaluation.passed == success && a.evaluation.star == (profile == 1));
            if day == 1 && profile == 3
                view = ecomaxx_dashboard_data(a,ecomaxx_daily_guide(a));
                assert(strcmp(view.score,'0 / 100') && view.fraction == 0 && all(view.above));
            end
            assert(branch.completed(day) == success);
            if day < 7, assert(branch.unlocked(day+1) == success); end
        end
        c = branch; % The low profile unlocked the next day.
    end
end

function checkBoundaries(a)
    c = eco_constants();
    [profiles,~,anchors] = eco_reference();
    assert(isequal([c.day1Score c.day7Score c.minimumScore c.starScore],[70 80 60 90]));
    targets = {'Overall score >= 70','Direct water <= 145 L','Electricity <= 5.3 kWh', ...
        'Transport <= 0.52 kg CO2e','Controllable appliance energy <= 1.87 kWh', ...
        'Electricity <= 5.3 kWh AND Direct water <= 145 L AND Transport <= 0.52 kg CO2e', ...
        'Overall score >= 80'};
    for day = 1:7
        evaluation = eco_score(profiles(1),day,true);
        assert(strcmp(eco_target_description(day,c),targets{day}));
        assert(strcmp(evaluation.targetDescription,targets{day}));
    end
    keys = {'energyKWh','directWaterL','lifecycleWaterL','transportCarbonKgCO2e','foodCarbonKgCO2e'};
    % Vary each numeric target alone, including each part of the Day 6 conjunction.
    days = [2 3 4 5 6 6 6];
    fields = [keys([2 1 4]),{'controllableApplianceKWh'},keys([1 2 4])];
    limits = [145 5.3 .52 1.87 5.3 145 .52];
    for k = 1:numel(days)
        for excess = [0 1e-7]
            d = profiles(1);
            d.(fields{k}) = limits(k)+excess;
            check(a,d,days(k),excess == 0,excess == 0);
        end
    end
    for limit = [c.day1Score c.day7Score c.minimumScore c.starScore]
        for shortfall = [0 1e-7]
            score = limit-shortfall;
            if score >= 70
                values = anchors(1,:)+(100-score)/30*(anchors(2,:)-anchors(1,:));
            else
                values = anchors(2,:)+(70-score)/70*(anchors(3,:)-anchors(2,:));
            end
            d = profiles(1);
            for k = 1:5, d.(keys{k}) = values(k); end
            day = 1;
            if limit == c.day7Score, day = 7; end
            if limit == c.minimumScore, day = 5; end
            met = shortfall == 0 || ismember(limit,[c.minimumScore c.starScore]);
            passed = shortfall == 0 || limit == c.starScore;
            s = check(a,d,day,met,passed);
            assert(abs(s.score-score)<1e-9);
            if score == 80
                partial = eco_score(d,7,false,2);
                assert(abs(partial.score-56) < 1e-9 && ~partial.targetMet);
                assert(isequal(partial.categoryScores,s.categoryScores));
            end
            assert(s.star == (limit == c.starScore && shortfall == 0));
        end
    end
end

function s = check(a,d,day,met,passed)
    a.day = day;
    a.footprint = d;
    a.evaluation = eco_score(d,day,true);
    s = a.evaluation;
    assert(s.targetMet == met && s.passed == passed);
    lines = ecomaxx_score_lines(a);
    labels = {'Target missed','Target met'};
    assert(any(strncmp(lines,labels{1+met},length(labels{1+met}))));
    c = ecomaxx_campaign_state('new',false);
    c.history = a;
    c = ecomaxx_campaign_state('progress',c);
    assert(c.completed(day) == passed);
    if day < 7, assert(c.unlocked(day+1) == passed); end
end
