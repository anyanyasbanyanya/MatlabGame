function ecomaxx_show_charts(parent, attempts, report)
    weekly = nargin == 3;
    if weekly
        [values,heading] = ecomaxx_chart_data(attempts,report);
        name = 'Weekly performance';
    else
        [values,heading] = ecomaxx_chart_data(attempts);
        name = 'Daily footprint';
    end
    if isempty(values)
        uiwait(msgbox(heading,name,'modal'));
    else
        % Build before making the window modal so plotting errors cannot lock input.
        viewer = figure('Name',name,'NumberTitle','off','Visible','off', ...
            'MenuBar','none','ToolBar','none','Color',[.12 .12 .12], ...
            'Units','normalized','Position',[.12 .1 .76 .8]);
        labels = {'Electricity','Direct water','Lifecycle water','Total carbon','Best successful score'};
        units = {'kWh','L','L','kg CO2e','Points out of 100'};
        colors = [.10 .56 .40; .16 .45 .72; .88 .39 .12; .49 .30 .70];
        slots = {3,4,5,6,[1 2]};
        for k = 1:size(values,2)
            if weekly
                ax = subplot(3,2,slots{k},'Parent',viewer);
                bar(ax,1:7,values(:,k),'FaceColor',colors(4,:));
                set(ax,'XTick',1:7,'XLim',[.5 7.5]);
                xlabel(ax,'Day','Color','white');
                if k == 5, ylim(ax,[0 100]); end
            else
                ax = subplot(2,2,k,'Parent',viewer);
                if exist('OCTAVE_VERSION','builtin')
                    hold(ax,'on');
                    for n = 1:4
                        bar(ax,n,values(n,k),'FaceColor',colors(n,:));
                    end
                else
                    bars = bar(ax,1:4,values(:,k),'FaceColor','flat');
                    bars.CData = colors;
                end
                set(ax,'XTick',1:4,'XTickLabel',{'Eco','Typical','High','Player'});
            end
            if weekly && exist('OCTAVE_VERSION','builtin')
                pos = get(ax,'Position');
                set(ax,'Position',pos + [0 .025 0 -.035]);
            end
            % Keep white ticks outside the white plotting area.
            set(ax,'Color','white','XColor','white','YColor','white','TickDir','out', ...
                'YGrid','on','GridColor',[.8 .8 .8],'GridAlpha',1);
            title(ax,labels{k},'Color','white');
            ylabel(ax,units{k},'Color','white');
        end
        if exist('OCTAVE_VERSION','builtin')
            uicontrol(viewer,'Style','text','Units','normalized','Position',[0 .95 1 .05], ...
                'String',heading,'ForegroundColor','white','BackgroundColor',get(viewer,'Color'));
        else
            sgtitle(viewer,heading,'Interpreter','none','Color','white');
        end
        set(viewer,'WindowStyle','modal','Visible','on');
        uiwait(viewer);
    end
    if isgraphics(parent), figure(parent); end
end
