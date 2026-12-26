function choice = ecomaxx_show_summary(attempt, lines, heading, buttons)
    choice = '';
    guide = ecomaxx_daily_guide(attempt);
    view = ecomaxx_dashboard_data(attempt,guide);
    [scores,comparisons,minimumWarning] = ecomaxx_score_lines(attempt);
    details = [scores {''} ecomaxx_footprint_lines(guide) {''} lines];

    background = [.08 .10 .13];
    card = [.13 .16 .20];
    white = [.96 .97 1];
    muted = [.76 .81 .87];
    green = [.36 .90 .66];
    red = [1 .52 .50];
    amber = [1 .77 .33];
    accent = muted;
    if isfinite(view.fraction)
        if attempt.evaluation.passed, accent = green; else, accent = amber; end
    end

    viewer = dialog('Name',heading,'Position',[0 0 880 620],'Color',background,'Visible','off');
    movegui(viewer,'center');
    dashboardLabel(viewer,[20 576 240 30],sprintf('Day %d results',attempt.day),22,white,'left','bold');
    dashboardLabel(viewer,[620 576 240 30],view.outcome,22,accent,'right','bold');
    dashboardLabel(viewer,[240 546 400 62],view.score,46,accent,'center','bold');
    barStrip(viewer,[282 537 316 9],view.fraction,accent);
    dashboardLabel(viewer,[240 505 400 24],view.rank,16,white,'center','bold');
    dashboardLabel(viewer,[12 538 245 22],'Environmental score',15,muted,'center','normal');
    dashboardLabel(viewer,[12 508 245 30],view.environmental,21,white,'center','bold');
    dashboardLabel(viewer,[623 538 245 22],'Responsibility penalty',15,muted,'center','normal');
    dashboardLabel(viewer,[623 508 245 30],view.penalty,21,white,'center','bold');

    dashboardFootprint(panel([16 222 418 278]),view,'Environmental footprint');

    routine = panel([446 222 418 278]);
    dashboardLabel(routine,[16 241 386 27],'Daily responsibilities',18,white,'left','bold');
    rules = attempt.responsibilities;
    states = {'Incomplete','Complete'};
    indicators = [red; green];
    for k = 1:numel(rules)
        y = 212 - (k-1)*28;
        index = 1 + rules(k).completed;
        dashboardLabel(routine,[16 y 265 23],rules(k).label,15,white,'left','normal');
        dashboardLabel(routine,[281 y 121 23],states{index},14,indicators(index,:),'right','bold');
    end
    count = sprintf('%d / %d completed',nnz([rules.completed]),numel(rules));
    dashboardLabel(routine,[16 43 386 23],count,15,white,'left','bold');
    if view.incomplete
        dashboardLabel(routine,[16 4 386 38],{'Low consumption does not mean the daily routine', ...
            'was completed.'},13,amber,'left','normal');
    end

    target = panel([16 100 848 110]);
    targetColor = muted;
    if isfinite(view.fraction)
        if attempt.evaluation.targetMet, targetColor = green; else, targetColor = red; end
    end
    dashboardLabel(target,[16 75 250 26],view.target,18,targetColor,'left','bold');
    if view.actionsMissing
        dashboardLabel(target,[16 48 250 22],'Missing required actions',14,amber,'left','bold');
    end
    dashboardLabel(target,[16 4 250 42],minimumWarning,14,amber,'left','normal');
    if isscalar(comparisons)
        dashboardLabel(target,[278 53 554 48],view.description,15,white,'left','bold');
        dashboardLabel(target,[278 8 554 38],comparisons{1},15,muted,'left','normal');
    else
        % Each Day 6 line already includes the actual value, limit and result.
        for k = 1:numel(comparisons)
            dashboardLabel(target,[278 78-(k-1)*32 554 24],comparisons{k},14,white,'left','normal');
        end
    end

    button(1,3,56,'Detailed results',@(~,~) showDetails(viewer,details));
    button(2,3,56,'Consumption guide',@(~,~) ecomaxx_show_guide(viewer,guide));
    button(3,3,56,'View charts',@(~,~) ecomaxx_show_charts(viewer,attempt));
    for k = 1:numel(buttons)
        button(k,numel(buttons),12,buttons{k},@choose);
    end
    set(viewer,'Visible','on');
    uiwait(viewer);

    function parent = panel(position)
        parent = uipanel(viewer,'Units','pixels','Position',position, ...
            'BorderType','none','BackgroundColor',card);
    end

    function button(index,total,y,caption,callback)
        x = 440 - total*224/2 + (index-1)*224 + 5;
        uicontrol(viewer,'Style','pushbutton','Position',[x y 214 34], ...
            'FontUnits','pixels','FontSize',15,'ForegroundColor',background, ...
            'BackgroundColor',white,'String',caption,'Callback',callback);
    end

    function choose(src,~)
        choice = get(src,'String');
        delete(viewer);
    end
end
