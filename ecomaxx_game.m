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
                        {'Enable developer mode for this campaign?', ...
                         'All mandatory responsibilities are required to unlock the next day.', ...
                         'Production progression is unavailable.'}, ...
                        'Start campaign', 'Enable developer mode', 'Cancel', 'Cancel');
                    if ~strcmp(choice, 'Enable developer mode')
                        continue
                    end
                    campaign = ecomaxx_campaign_state('new', true);
                end
                playCampaign();
            case 2
                uiwait(msgbox({ ...
                    'Move with WASD or the arrow keys.', ...
                    'Press E near an object or on campus to interact.', ...
                    'Press T for responsibilities or the end-of-day summary and L for the log.', ...
                    'Use F1-F4 to change apartment views.', ...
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
            destination = ecomaxx_play_day(daily, @recordDay);
            campaign = ecomaxx_campaign_state('abandon', campaign, daily.attemptId);
            if ~strcmp(destination, 'retry')
                dayNumber = ecomaxx_campaign_menu(campaign);
            end
        end
    end

    function lines = recordDay(daily)
        [campaign, attempt] = ecomaxx_campaign_state('finish', campaign, daily);
        lines = {'Production progression: Unavailable'};
        if isempty(attempt)
            return
        end
        if attempt.developerPassed
            lines{end + 1} = 'Developer-mode completion recorded.';
            if attempt.day == numel(campaign.days) && campaign.developerCompleted
                lines{end + 1} = 'Seven-day developer campaign completed!';
            elseif attempt.day < numel(campaign.days)
                lines{end + 1} = sprintf('Day %d is unlocked.', attempt.day + 1);
            end
        else
            lines{end + 1} = 'Developer-mode completion requires all mandatory responsibilities.';
        end
    end
end
