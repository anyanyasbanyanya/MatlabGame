function ecomaxx_show_guide(parent, guide)
    viewer = dialog('Name','What do these numbers mean?', 'Position',[0 0 510 300]);
    movegui(viewer,'center');
    uicontrol(viewer,'Style','text','Position',[15 250 480 35], ...
        'HorizontalAlignment','left','FontWeight','bold','String',guide.title);
    selector = uicontrol(viewer,'Style','popupmenu','Position',[15 215 240 30], ...
        'String',guide.labels,'Value',guide.initial,'Callback',@refresh);
    detail = uicontrol(viewer,'Style','edit','Max',2,'Min',0,'Enable','inactive', ...
        'HorizontalAlignment','left','Position',[15 55 480 150]);
    uicontrol(viewer,'Style','pushbutton','Position',[405 12 90 30], ...
        'String','Close','Callback',@(~,~) delete(viewer));
    refresh();
    uiwait(viewer);
    if isgraphics(parent), figure(parent); end

    function refresh(varargin)
        k = get(selector,'Value');
        value = 'Unavailable';
        if isfinite(guide.values(k)), value = sprintf('%.6g',guide.values(k)); end
        set(detail,'String',sprintf('%s: %s\n\n%s',guide.labels{k},value,guide.text{k}));
    end
end
