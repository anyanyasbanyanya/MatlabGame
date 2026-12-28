function showDetails(parent,lines)
    if exist('OCTAVE_VERSION','builtin')
        lines = strrep(lines,'|','-');
    end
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
