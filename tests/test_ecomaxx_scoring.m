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
    assert(isequaln(r,ecomaxx_campaign_report(c.history)));
    partial = ecomaxx_campaign_report(c.history(1:end-1));
    assert(~partial.completed && isempty(partial.weeklyTotals) && isnan(partial.score));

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
            assert(branch.completed(day) == success);
            if day < 7, assert(branch.unlocked(day+1) == success); end
        end
        c = branch; % The low profile unlocked the next day.
    end
end

function checkBoundaries(a)
    c = eco_constants();
    [profiles,~,anchors] = eco_reference();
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
