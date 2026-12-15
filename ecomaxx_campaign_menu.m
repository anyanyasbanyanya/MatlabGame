function dayNumber = ecomaxx_campaign_menu(campaign)
    % Return an available day, or zero to go back to the main menu.
    dayNumber = 0;
    count = numel(campaign.days);
    window = dialog('Name', 'Ecomaxx - Campaign', 'Position', [0 0 640 365]);
    movegui(window, 'center');

    progress = sprintf('Developer mode  |  %d of %d days completed', ...
        nnz(campaign.completed), count);
    if campaign.developerCompleted
        progress = 'Seven-day developer campaign completed!';
    end
    uicontrol(window, 'Style', 'text', 'Position', [15 330 610 22], ...
        'HorizontalAlignment', 'left', 'FontWeight', 'bold', 'String', progress);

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
