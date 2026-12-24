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
                    'Press T for responsibilities and L for the log.', ...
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
            daily = ecomaxx_play_day(daily);
            dayNumber = 0;
            if strcmp(daily.phase, 'completed')
                [campaign, attempt] = ecomaxx_campaign_state('finish', campaign, daily);
                if ~isempty(attempt)
                    [lines, heading] = ecomaxx_responsibility_lines(daily);
                    summary = [lines, completionLines(campaign, attempt)];
                    choose = @(buttons) ecomaxx_show_summary(attempt, summary, heading, buttons);
                    dayNumber = ecomaxx_completion_day(campaign, attempt, choose, @showReport);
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

function showReport()
    uiwait(msgbox('In development', 'Weekly Report', 'modal'));
end

function lines = completionLines(campaign, attempt)
    lines = {'Production progression: Unavailable'};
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
