function dashboardLabel(parent,position,caption,sizePx,color,alignment,weight)
    if exist('OCTAVE_VERSION','builtin')
        caption = strrep(caption,'|','-'); % Qt splits labels at vertical bars.
    end
    if isgraphics(parent,'figure')
        background = get(parent,'Color');
    else
        background = get(parent,'BackgroundColor');
    end
    uicontrol(parent,'Style','text','Position',position,'String',caption, ...
        'FontUnits','pixels','FontSize',sizePx,'FontWeight',weight, ...
        'HorizontalAlignment',alignment,'ForegroundColor',color,'BackgroundColor',background);
end
