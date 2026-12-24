function dayNumber = ecomaxx_campaign_menu(campaign)
    % Return an available day, or zero to go back to the main menu.
    dayNumber = 0;
    campaign = ecomaxx_campaign_state('progress',campaign);
    count = numel(campaign.days);
    window = dialog('Name', 'Ecomaxx - Campaign', 'Position', [0 0 640 365]);
    movegui(window, 'center');

    modes = {'Campaign','Developer mode'};
    progress = sprintf('%s  |  %d of %d days completed', ...
        modes{1+campaign.developerMode}, nnz(campaign.completed), count);
    if all(campaign.completed)
        uicontrol(window,'Style','pushbutton','Position',[500 10 125 28], ...
            'String','Weekly Report','Callback',@(~,~) ecomaxx_show_report(campaign.history));
    end
    uicontrol(window, 'Style', 'text', 'Position', [15 330 610 22], ...
        'HorizontalAlignment', 'left', 'FontWeight', 'bold', 'String', progress);

    report = ecomaxx_campaign_report(campaign.history);
    for n = 1:count
        day = campaign.days(n);
        y = 290 - 39 * (n - 1);
        status = 'Locked';
        action = 'Play';
        enabled = 'off';
        if campaign.completed(n)
            status = 'Completed';
            action = 'Replay';
            enabled = 'on';
        elseif campaign.unlocked(n)
            status = 'Unlocked';
            enabled = 'on';
        end
        label = sprintf('Day %d  |  %s  |  %s\n%s  |  Attempts %d', ...
            day.number, day.name, day.theme, status, campaign.attemptCounts(n));
        if campaign.completed(n)
            label = sprintf('%s  |  Best: %.2f / 100', label, report.bestScores(n));
        end
        uicontrol(window, 'Style', 'text', 'Position', [15 y 505 34], ...
            'HorizontalAlignment', 'left', 'String', label);
        uicontrol(window, 'Style', 'pushbutton', 'Position', [520 y+5 105 27], ...
            'String', action, 'Enable', enabled, 'Callback', @(~, ~) chooseDay(n));
    end

    uicontrol(window, 'Style', 'pushbutton', 'Position', [15 10 105 28], ...
        'String', 'Main menu', 'Callback', @(~, ~) delete(window));
    uiwait(window);

    function chooseDay(n)
        if isgraphics(window) && campaign.unlocked(n)
            dayNumber = n;
            delete(window);
        end
    end
end
