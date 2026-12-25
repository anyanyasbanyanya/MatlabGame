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
    label(viewer,[20 576 240 30],sprintf('Day %d results',attempt.day),22,white,'left','bold');
    label(viewer,[620 576 240 30],view.outcome,22,accent,'right','bold');
    label(viewer,[240 546 400 62],view.score,46,accent,'center','bold');
    barStrip(viewer,[282 537 316 9],view.fraction,accent);
    label(viewer,[240 505 400 24],view.rank,16,white,'center','bold');
    label(viewer,[12 538 245 22],'Environmental score',15,muted,'center','normal');
    label(viewer,[12 508 245 30],view.environmental,21,white,'center','bold');
    label(viewer,[623 538 245 22],'Responsibility penalty',15,muted,'center','normal');
    label(viewer,[623 508 245 30],view.penalty,21,white,'center','bold');

    footprint = panel([16 222 418 278]);
    label(footprint,[16 241 386 27],'Environmental footprint',18,white,'left','bold');
    names = {'Electricity','Direct water','Lifecycle water','Total carbon'};
    units = {'kWh','L','L','kg CO2e'};
    colors = [amber; .34 .68 1; .24 .83 .78; .76 .60 1];
    for k = 1:4
        y = 181 - (k-1)*58;
        actual = 'Unavailable';
        if isfinite(view.fractions(k))
            actual = sprintf('%.2f %s',guide.values(k),units{k});
        end
        label(footprint,[16 y+32 180 21],names{k},15,white,'left','bold');
        label(footprint,[196 y+32 206 21],actual,15,white,'right','bold');
        barStrip(footprint,[16 y+22 386 7],view.fractions(k),colors(k,:));
        typical = sprintf('Typical: %.2f %s',view.typical(k),units{k});
        label(footprint,[16 y 224 19],typical,13,muted,'left','normal');
        if view.above(k)
            label(footprint,[244 y 158 19],'Above typical',13,amber,'right','bold');
        end
    end

    routine = panel([446 222 418 278]);
    label(routine,[16 241 386 27],'Daily responsibilities',18,white,'left','bold');
    rules = attempt.responsibilities;
    states = {'Incomplete','Complete'};
    indicators = [red; green];
    for k = 1:numel(rules)
        y = 212 - (k-1)*28;
        index = 1 + rules(k).completed;
        label(routine,[16 y 265 23],rules(k).label,15,white,'left','normal');
        label(routine,[281 y 121 23],states{index},14,indicators(index,:),'right','bold');
    end
    count = sprintf('%d / %d completed',nnz([rules.completed]),numel(rules));
    label(routine,[16 43 386 23],count,15,white,'left','bold');
    if view.incomplete
        label(routine,[16 4 386 38],{'Low consumption does not mean the daily routine', ...
            'was completed.'},13,amber,'left','normal');
    end

    target = panel([16 100 848 110]);
    targetColor = muted;
    if isfinite(view.fraction)
        if attempt.evaluation.targetMet, targetColor = green; else, targetColor = red; end
    end
    label(target,[16 75 250 26],view.target,18,targetColor,'left','bold');
    if view.actionsMissing
        label(target,[16 48 250 22],'Missing required actions',14,amber,'left','bold');
    end
    label(target,[16 4 250 42],minimumWarning,14,amber,'left','normal');
    if numel(comparisons) == 1
        label(target,[278 53 554 48],view.description,15,white,'left','bold');
        label(target,[278 8 554 38],comparisons{1},15,muted,'left','normal');
    else
        % Each Day 6 line already includes the actual value, limit and result.
        for k = 1:numel(comparisons)
            label(target,[278 78-(k-1)*32 554 24],comparisons{k},14,white,'left','normal');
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

function label(parent,position,caption,sizePx,color,alignment,weight)
    if isgraphics(parent,'figure')
        background = get(parent,'Color');
    else
        background = get(parent,'BackgroundColor');
    end
    uicontrol(parent,'Style','text','Position',position,'String',caption, ...
        'FontUnits','pixels','FontSize',sizePx,'FontWeight',weight, ...
        'HorizontalAlignment',alignment,'ForegroundColor',color,'BackgroundColor',background);
end

function barStrip(parent,position,fraction,color)
    uipanel(parent,'Units','pixels','Position',position,'BorderType','none', ...
        'BackgroundColor',[.26 .30 .36]);
    if isfinite(fraction) && fraction > 0
        position(3) = max(1,round(position(3)*fraction));
        uipanel(parent,'Units','pixels','Position',position,'BorderType','none', ...
            'BackgroundColor',color);
    end
end

function showDetails(parent,lines)
    viewer = dialog('Name','Detailed results','Position',[0 0 640 490]);
    movegui(viewer,'center');
    detail = uicontrol(viewer,'Style','edit','Max',2,'Min',0,'Enable','inactive', ...
        'HorizontalAlignment','left','Position',[12 54 616 424],'String',lines(:), ...
        'ForegroundColor',[.08 .10 .13],'BackgroundColor',[.97 .98 1]);
    if exist('textwrap','file')
        lines = textwrap(detail,lines(:));
    end
    set(detail,'String',strjoin(lines(:).',newline));
    uicontrol(viewer,'Style','pushbutton','Position',[528 12 100 30], ...
        'String','Close','Callback',@(~,~) delete(viewer));
    uiwait(viewer);
    if isgraphics(parent), figure(parent); end
end
