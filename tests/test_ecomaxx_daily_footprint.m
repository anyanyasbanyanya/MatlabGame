function test_ecomaxx_daily_footprint()
    campaign = ecomaxx_campaign_state('new',true);
    [campaign,state] = ecomaxx_campaign_state('start',campaign,1);
    ids = ecomaxx_ids();
    i = ids.interaction;
    a = state.config.activities;
    tea = ecomaxx_activity(i.kettle);
    empty = checkLive(state);
    assert(strcmp(empty{1}, 'Day 1  |  07:00'));
    assert(strcmp(empty{3}, 'Electricity (kWh): 1.74795'));
    assert(strcmp(empty{4}, 'Direct water (L): 24'));
    assert(strcmp(empty{5}, 'Lifecycle water (L): 0'));
    state = take(state,tea,1);
    drinkLines = checkLive(state);
    assert(~strcmp(empty{3}, drinkLines{3}));
    assert(strcmp(drinkLines{5}, 'Lifecycle water (L): 30'));
    state = take(state,a.breakfast,3);
    state = take(state,ecomaxx_activity(i.microwave),2);
    cancelled = ecomaxx_process_activity(state,ecomaxx_activity_result(tea,[]));
    assert(isequaln(cancelled,state));
    open = ecomaxx_finish_day(state,false);
    [same,attempt] = ecomaxx_campaign_state('finish',campaign,open);
    assert(isempty(attempt) && isequaln(same,campaign));

    partial = checkLive(state);
    assert(strcmp(partial{1}, 'Day 1  |  07:29'));
    done = ecomaxx_finish_day(state,true);
    [campaign,first] = ecomaxx_campaign_state('finish',campaign,done);
    assert(first.finalMinutes == 449 && numel(first.activityLog) == 3);
    assert(~first.mandatorySatisfied && first.footprint.dataComplete);
    assert(first.evaluation.environmentalScore == 100 && first.evaluation.missingCount == 5);
    assert(first.evaluation.score == 25 && ~first.evaluation.targetMet);
    assert(~first.evaluation.passed && ~first.evaluation.star && ~campaign.unlocked(2));
    [same,duplicate] = ecomaxx_campaign_state('finish',campaign,done);
    assert(isempty(duplicate) && isequaln(same,campaign));

    % Independent arithmetic for the 07:29 tea, pasta and microwave route.
    heat = .25*4.186*80/(3600*.85);
    active = heat + 1.5*15/60 + 1*3/60;
    power = [active, 200/365, 4*.010*24, .002*(24-3/60), .003*24, .005*24];
    food = .002*17.6 + .085*1.57 + .150*2.09;
    guide = ecomaxx_daily_guide(first);
    assert(isequal(partial(3:6), ecomaxx_footprint_lines(guide)));
    closeEnough(guide.values,[sum(power), .25+5+.85+24, 30+161.5+27, sum(power)*.5+food]);
    closeEnough(guide.amounts{1},power);
    closeEnough(guide.amounts{2},[6.1 24]);
    closeEnough(guide.amounts{3},[30 188.5]);
    closeEnough(guide.amounts{4},[.5*sum(power) food 0]);
    for k = 1:4, closeEnough(sum(guide.amounts{k}),guide.values(k)); end
    assert(isequaln(guide,ecomaxx_daily_guide(campaign.history(1))));

    saved = first;
    saved.activityLog = [];
    [charts,heading] = ecomaxx_chart_data(saved);
    closeEnough(charts(4,:),guide.values);
    has(heading{1},'Incomplete');
    refs = eco_reference();
    for k = 1:3
        d = refs(k);
        closeEnough(charts(k,:),[d.energyKWh d.directWaterL d.lifecycleWaterL d.carbonKgCO2e]);
    end
    saved.footprint.carbonKgCO2e = NaN;
    assert(isempty(ecomaxx_chart_data(saved)));
    assert(isempty(ecomaxx_chart_data(rmfield(first,'footprint'))));

    drink = ecomaxx_row_guide(first.activityLog(1),state.config);
    pasta = ecomaxx_row_guide(first.activityLog(2),state.config);
    assert(drink.initial == 3 && pasta.initial == 3);
    has(drink.text{3},'You put 0.25 L in the kettle.');
    has(drink.text{3},'30 L as the water footprint of producing enough tea leaves for one cup.');
    has(pasta.text{3},'85 g dry pasta: 161.5 L');
    has(pasta.text{3},'150 g tomato: 27 L');
    has(pasta.text{2},'5.85 L');
    closeEnough([drink.values(2:3),pasta.values(2:3)],[.25 30 5.85 188.5]);

    [campaign,replay] = ecomaxx_campaign_state('start',campaign,1);
    replay = take(replay,tea,3);
    drink = ecomaxx_row_guide(replay.activityLog(end),state.config);
    has(drink.text{3},'1.7 L'); has(drink.text{3},'30 L');
    replay = take(replay,a.outbound,2); % Bus
    checkLive(replay);
    replay = take(replay,a.class,1);    % No laptop
    replay = take(replay,a.lunch,6);    % Beef burger
    replay = take(replay,a.inbound,3);  % Car
    replay = take(replay,a.dinner,3);
    classGuide = ecomaxx_row_guide(replay.activityLog(3),state.config);
    assert(classGuide.values(1)==0);
    has(classGuide.text{1},'0 minutes within the 60-minute class');
    for k = 1:5
        replay = take(replay,ecomaxx_activity(i.toilet),1);
        if k == 1 || k == 5
            [~,snapshot] = ecomaxx_campaign_state('finish',campaign,ecomaxx_finish_day(replay,true));
            g = ecomaxx_daily_guide(snapshot);
            closeEnough(g.amounts{2},[1.7+5+5.85+6*k,6*max(0,4-k)]);
        end
    end
    [campaign,second] = ecomaxx_campaign_state('finish',campaign,ecomaxx_finish_day(replay,true));
    assert(isequaln(campaign.history(1),first) && second.attemptId ~= first.attemptId);
    d = second.footprint;
    assert(isequal({d.events(2:5).location},{'home','campus','campus','campus'}));
    assert(d.events(3).choice==0 && d.events(3).energyKWh==0 && d.events(4).choice==6);
    closeEnough(d.transportCarbonKgCO2e,2.5*(.104+.170));
    closeEnough(d.energyKWh,1.7/.25*heat + 2*.375 + sum(power(2:end)) + .002*3/60);
    closeEnough(d.carbonKgCO2e,.5*d.energyKWh + d.transportCarbonKgCO2e + ...
        food + .08*1.57+.1*2.09+.1*99.48);
    closeEnough(d.lifecycleWaterL,30+188.5+.08*1300+.1*180+.1*15400);

    % Legacy/corrupt confirmed data cannot turn into a plausible daily total.
    [campaign,old] = ecomaxx_campaign_state('start',campaign,1);
    fixtures = [i.shower i.tv i.computer i.washer i.sink i.kitchenSink i.kitchenSink];
    selections = [1 2 3 1 3 1 3];
    for k = 1:numel(fixtures)
        old = take(old,ecomaxx_activity(fixtures(k)),selections(k));
    end
    [~,fixtureDay] = ecomaxx_campaign_state('finish',campaign,ecomaxx_finish_day(old,true));
    g = ecomaxx_daily_guide(fixtureDay);
    closeEnough(g.amounts{1}(4:6),[.002*24 .003*23 .005*22]);
    closeEnough(g.amounts{2},[5*7.9+45+3*3.8+(30+142.5)*3/12 24]);
    old = take(old,tea,1);
    row = old.activityLog(end);
    for field = {'choice','location','durationMinutes'}
        old.activityLog = rmfield(row,field{1});
        checkIncomplete(campaign,old);
    end
    old.activityLog = row;
    old.activityLog.durationMinutes = 2;
    checkIncomplete(campaign,old);
    old.activityLog = row;
    old.activityLog.choice = [1 7];
    checkIncomplete(campaign,old);
    missing = ecomaxx_row_guide(rmfield(row,{'choice','lifecycleWaterL'}),old.config);
    assert(isnan(missing.values(3)) && missing.values(2)==.25);
    has(missing.text{3},'unavailable');
    legacy = ecomaxx_daily_guide(rmfield(first,'footprint'));
    assert(all(isnan(legacy.values)));
    normal = ecomaxx_campaign_state('new',false);
    [normal,fresh] = ecomaxx_campaign_state('start',normal,1);
    full = ecomaxx_test_route(fresh);
    live = checkLive(full);
    [~,finished] = ecomaxx_campaign_state('finish',normal,ecomaxx_finish_day(full,true));
    assert(isequal(live(3:6), ecomaxx_footprint_lines(ecomaxx_daily_guide(finished))));
    disp('Daily adapter, finish, history and contextual guide checks passed.');
end

function lines = checkLive(state)
    before = state;
    lines = ecomaxx_live_footprint(state);
    assert(isequaln(before,state));
    d = ecomaxx_attempt_footprint(state.activityLog,state.config);
    assert(isequal(lines(3:6), {sprintf('Electricity (kWh): %.6g',d.energyKWh), ...
        sprintf('Direct water (L): %.6g',d.directWaterL), ...
        sprintf('Lifecycle water (L): %.6g',d.lifecycleWaterL), ...
        sprintf('Total carbon (kg CO2e): %.6g',d.carbonKgCO2e)}));
    has(lines{end},'full-day passive consumption');
end

function checkIncomplete(campaign,state)
    lines = ecomaxx_live_footprint(state);
    has(lines{3},'Unavailable. Row 1');
    assert(numel(lines) == 5);
    [campaign,attempt] = ecomaxx_campaign_state('finish',campaign,ecomaxx_finish_day(state,true));
    assert(isnan(attempt.evaluation.score) && ~attempt.evaluation.passed && ~attempt.evaluation.star);
    assert(~campaign.unlocked(2));
    guide = ecomaxx_daily_guide(attempt);
    assert(isempty(ecomaxx_chart_data(attempt)));
    assert(~attempt.footprint.dataComplete && all(isnan(guide.values)));
end

function state = take(state,activity,index)
    [state,message] = ecomaxx_process_activity(state,ecomaxx_activity_result(activity,index));
    assert(isempty(message));
end

function has(line,fragment)
    assert(~isempty(strfind(line,fragment)));
end

function closeEnough(actual,expected)
    assert(isequal(size(actual),size(expected)) && all(abs(actual-expected)<1e-10));
end
