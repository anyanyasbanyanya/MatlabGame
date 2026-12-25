function choice = ecomaxx_show_summary(attempt, lines, heading, buttons)
    choice = '';
    guide = ecomaxx_daily_guide(attempt);
    responsibilities = lines;
    lines = ecomaxx_score_lines(attempt);
    lines{end+1} = '';
    if all(isfinite(guide.values))
        for k = 1:4
            lines{end+1} = sprintf('%s: %.6g',guide.labels{k},guide.values(k));
        end
    else
        lines{end+1} = ['Daily footprint: ' guide.text{1}];
    end
    lines = [lines, {''}, responsibilities];
    viewer = dialog('Name',heading,'Position',[0 0 530 435]);
    movegui(viewer,'center');
    detail = uicontrol(viewer,'Style','edit','Max',2,'Min',0,'Enable','inactive', ...
        'HorizontalAlignment','left','Position',[12 90 506 333],'String',lines(:));
    set(detail,'String',textwrap(detail,lines(:)));
    uicontrol(viewer,'Style','pushbutton','Position',[12 49 220 30], ...
        'String','What do these numbers mean?','Callback',@(~,~) ecomaxx_show_guide(viewer,guide));
    uicontrol(viewer,'Style','pushbutton','Position',[242 49 110 30], ...
        'String','View charts','Callback',@(~,~) ecomaxx_show_charts(viewer,attempt));
    for k = 1:numel(buttons)
        uicontrol(viewer,'Style','pushbutton','Position',[12+(k-1)*165 10 155 30], ...
            'String',buttons{k},'Callback',@choose);
    end
    uiwait(viewer);

    function choose(src,~)
        choice = get(src,'String');
        delete(viewer);
    end
end
