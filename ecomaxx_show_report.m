function ecomaxx_show_report(history)
    r = ecomaxx_campaign_report(history);
    view = ecomaxx_dashboard_data(r);
    background = [.08 .10 .13];
    card = [.13 .16 .20];
    white = [.96 .97 1];
    muted = [.76 .81 .87];
    green = [.36 .90 .66];
    amber = [1 .77 .33];
    accent = muted;
    if r.completed, accent = green; end
    window = dialog('Name','Weekly Report','Position',[0 0 880 490], ...
        'Color',background,'Visible','off');
    movegui(window,'center');
    dashboardLabel(window,[20 446 220 30],'Weekly results',22,white,'left','bold');
    dashboardLabel(window,[240 416 400 62],view.score,46,accent,'center','bold');
    barStrip(window,[282 407 316 9],view.fraction,accent);
    dashboardLabel(window,[240 375 400 24],view.rank,16,white,'center','bold');
    dashboardLabel(window,[12 408 245 22],'Days completed',15,muted,'center','normal');
    count = sprintf('%d / 7',nnz(r.bestAttemptIndex));
    dashboardLabel(window,[12 378 245 30],count,21,white,'center','bold');
    dashboardLabel(window,[623 408 245 22],'Achievement stars',15,muted,'center','normal');
    dashboardLabel(window,[623 378 245 30],sprintf('%d / 7',r.starCount),21,amber,'center','bold');

    footprint = uipanel(window,'Units','pixels','Position',[16 92 418 278], ...
        'BorderType','none','BackgroundColor',card);
    if r.completed
        dashboardFootprint(footprint,view,'Weekly footprint');
    else
        dashboardLabel(footprint,[16 241 386 27],'Weekly footprint',18,white,'left','bold');
        dashboardLabel(footprint,[16 137 386 26],'Pending',18,muted,'center','bold');
        dashboardLabel(footprint,[16 100 386 35],'Pass all seven days to see weekly totals.', ...
            15,muted,'center','normal');
    end

    daily = uipanel(window,'Units','pixels','Position',[446 92 418 278], ...
        'BorderType','none','BackgroundColor',card);
    dashboardLabel(daily,[16 241 386 27],'Best daily scores',18,white,'left','bold');
    for day = 1:7
        y = 207 - (day-1)*32;
        dashboardLabel(daily,[16 y 56 22],sprintf('Day %d',day),14,white,'left','bold');
        score = r.bestScores(day);
        barStrip(daily,[75 y+8 122 7],score/100,green);
        if r.bestAttemptIndex(day) == 0
            dashboardLabel(daily,[212 y 190 22],'Pending',14,muted,'left','normal');
            continue
        end
        dashboardLabel(daily,[201 y 64 22],sprintf('%.2f',score),14,white,'right','bold');
        dashboardLabel(daily,[279 y 72 22],r.ranks{day},14,muted,'left','normal');
        if r.stars(day)
            dashboardLabel(daily,[352 y 50 22],'Star',14,amber,'right','bold');
        end
    end
    note = 'Each day uses its highest passing score across retries and replays. The first attempt at that score wins a tie.';
    dashboardLabel(window,[16 57 848 23],note,14,muted,'center','normal');
    captions = {'Detailed results','View charts','Close'};
    callbacks = {@(~,~) showDetails(window,reportLines(r,note)), ...
        @(~,~) ecomaxx_show_charts(window,history,r), @(~,~) delete(window)};
    for k = 1:3
        uicontrol(window,'Style','pushbutton','Position',[109+(k-1)*224 12 214 34], ...
            'FontUnits','pixels','FontSize',15,'ForegroundColor',background, ...
            'BackgroundColor',white,'String',captions{k},'Callback',callbacks{k});
    end
    set(window,'Visible','on');
    uiwait(window);
end

function lines = reportLines(r,note)
    days = cell(1,7);
    stars = {'','  -  Star'};
    for day = 1:7
        days{day} = sprintf('Day %d  -  Pending',day);
        if r.bestAttemptIndex(day) > 0
            days{day} = sprintf('Day %d  -  Attempt ID %d  -  %.6g / 100  -  %s%s', ...
                day,r.attemptIds(day),r.bestScores(day),r.ranks{day},stars{1+r.stars(day)});
        end
    end
    heading = sprintf('%d of 7 days passed',nnz(r.bestAttemptIndex));
    detail = {'Finish all seven days to see your weekly totals.'};
    if r.completed
        heading = sprintf('Campaign score %.6g / 100   -   %s   -   %d of 7 stars', ...
            r.score,r.rank,r.starCount);
        t = r.weeklyTotals;
        detail = {sprintf('Electricity     %.6g kWh',t.energyKWh), ...
            sprintf('Direct water     %.6g L',t.directWaterL), ...
            sprintf('Lifecycle water     %.6g L',t.lifecycleWaterL), ...
            sprintf('Total carbon     %.6g kg CO2e',t.carbonKgCO2e), ...
            sprintf('Electricity %.6g   /   Dietary %.6g   /   Transport %.6g   (kg CO2e)', ...
                t.electricityCarbonKgCO2e,t.foodCarbonKgCO2e,t.transportCarbonKgCO2e)};
    end
    lines = [{heading,''} days {''} detail {'',note}];
end
