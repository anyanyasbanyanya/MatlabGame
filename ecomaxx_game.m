function ecomaxx_game()
    % Keep one campaign in memory for the lifetime of the main menu.
    projectPath = fileparts(mfilename('fullpath'));
    addpath(fullfile(projectPath, 'locations'));
    campaign = [];

    while true
        switch menu('Ecomaxx', 'Start campaign', 'How to play', 'Exit')
            case 1
                if isempty(campaign)
                    choice = questdlg( ...
                        'Choose a campaign mode.', 'Start campaign', ...
                        'Play campaign', 'Enable developer mode', 'Cancel', 'Play campaign');
                    if ~ismember(choice, {'Play campaign','Enable developer mode'})
                        continue
                    end
                    campaign = ecomaxx_campaign_state('new', strcmp(choice,'Enable developer mode'));
                end
                playCampaign();
            case 2
                uiwait(msgbox({ ...
                    'Move with WASD or the arrow keys.', ...
                    'Press E near an object or on campus to interact.', ...
                    'Press T for responsibilities and L for the log.', ...
                    'In developer mode, use F1-F4 to inspect the map.', ...
                    'Return home and use E at the bed to finish the day.', ...
                    'Use Campaign menu or Esc to leave a day.'}, 'How to play', 'modal'));
            otherwise
                return
        end
    end

    function playCampaign()
        dayNumber = ecomaxx_campaign_menu(campaign);
        while dayNumber > 0
            [campaign, daily] = ecomaxx_campaign_state('start', campaign, dayNumber);
            daily = ecomaxx_play_day(daily);
            dayNumber = 0;
            if strcmp(daily.phase, 'completed')
                [campaign, attempt] = ecomaxx_campaign_state('finish', campaign, daily);
                if ~isempty(attempt)
                    [lines, heading] = ecomaxx_responsibility_lines(daily);
                    choose = @(buttons) ecomaxx_show_summary(attempt, lines, heading, buttons);
                    dayNumber = ecomaxx_completion_day(campaign, attempt, choose, ...
                        @() ecomaxx_show_report(campaign.history));
                end
            else
                campaign = ecomaxx_campaign_state('abandon', campaign, daily.attemptId);
            end
            if dayNumber == 0
                dayNumber = ecomaxx_campaign_menu(campaign);
            end
        end
    end

end
