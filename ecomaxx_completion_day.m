function dayNumber = ecomaxx_completion_day(campaign, attempt, choose, showReport)
    % Resolve one recorded attempt. Zero returns to the campaign selector.
    day = attempt.day;
    buttons = {'Retry Day', 'Campaign Menu'};
    campaign = ecomaxx_campaign_state('progress',campaign);
    if isfield(attempt,'evaluation') && isfield(attempt.evaluation,'passed') && ...
            isequal(attempt.evaluation.passed,true)
        buttons = {'Replay Day', 'Campaign Menu'};
        if day == numel(campaign.days) && all(campaign.completed)
            buttons = [{'Weekly Report'}, buttons];
        elseif day < numel(campaign.days) && campaign.unlocked(day + 1)
            buttons = [{'Next Day'}, buttons];
        end
    end

    dayNumber = 0;
    while true
        choice = choose(buttons);
        if isempty(choice) || ~any(strcmp(choice, buttons))
            return
        end
        switch choice
            case 'Weekly Report'
                showReport();
            case 'Next Day'
                dayNumber = day + 1;
                return
            case {'Retry Day', 'Replay Day'}
                dayNumber = day;
                return
            otherwise
                return
        end
    end
end
