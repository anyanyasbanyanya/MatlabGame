function [campaign, result] = ecomaxx_campaign_state(action, varargin)
    % In-memory campaign transitions. See GAMEPLAY.txt for the interface.
    result = [];
    switch action
        case 'new'
            campaign = newCampaign(varargin{:});
        case 'progress'
            campaign = progress(varargin{1});
        case 'start'
            [campaign, result] = startAttempt(varargin{:});
        case 'finish'
            [campaign, result] = finishAttempt(varargin{:});
        case 'abandon'
            campaign = abandonAttempt(varargin{:});
        otherwise
            error('Ecomaxx:UnknownCampaignAction', 'Unknown campaign action.');
    end
end

function campaign = newCampaign(developerMode)
    validateattributes(developerMode, {'logical'}, {'scalar'});
    campaign.days = ecomaxx_campaign_days();
    campaign.developerMode = developerMode;
    campaign.developerCompleted = false;
    campaign.unlocked = false(size(campaign.days));
    campaign.unlocked(1) = true;
    campaign.completed = false(size(campaign.days));
    campaign.attemptCounts = zeros(size(campaign.days));
    campaign.activeAttempt = [];
    campaign.history = struct('attemptId', {}, 'day', {}, 'finalMinutes', {}, ...
        'activityLog', {}, 'responsibilities', {}, 'developerMode', {}, ...
        'mandatorySatisfied', {}, 'developerPassed', {}, ...
        'sustainabilityScore', {}, 'environmentalTarget', {}, 'productionStatus', {}, 'footprint', {}, 'evaluation', {});
end

function [campaign, daily] = startAttempt(campaign, dayNumber)
    validateattributes(dayNumber, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', '>=', 1, '<=', numel(campaign.days)});
    campaign = progress(campaign);
    if ~campaign.developerMode && ~campaign.unlocked(dayNumber)
        error('Ecomaxx:LockedDay', 'Day %d is locked.', dayNumber);
    end
    if ~isempty(campaign.activeAttempt)
        error('Ecomaxx:ActiveAttempt', 'Finish or abandon the current attempt first.');
    end

    definition = campaign.days(dayNumber);
    config = definition.config;
    config.development = config.development && campaign.developerMode;
    daily = ecomaxx_game_state(definition.startMinutes, config);
    daily.day = definition.number;

    campaign.attemptCounts(dayNumber) = campaign.attemptCounts(dayNumber) + 1;
    daily.attemptId = sum(campaign.attemptCounts);
    campaign.activeAttempt = struct('id', daily.attemptId, 'day', dayNumber);
end

function [campaign, attempt] = finishAttempt(campaign, daily)
    attempt = [];
    active = campaign.activeAttempt;
    if isempty(active) || ~isfield(daily, 'attemptId') || ...
            daily.attemptId ~= active.id || daily.day ~= active.day || ...
            ~strcmp(daily.phase, 'completed')
        return
    end

    attempt.attemptId = active.id;
    attempt.day = active.day;
    attempt.finalMinutes = daily.timeMinutes;
    attempt.activityLog = daily.activityLog;
    attempt.responsibilities = struct('label', {daily.config.rules.label}, ...
        'completed', num2cell(daily.completed));
    attempt.developerMode = campaign.developerMode;
    attempt.mandatorySatisfied = all(daily.completed);
    attempt.footprint = ecomaxx_attempt_footprint(daily.activityLog, daily.config);
    attempt.evaluation = eco_score(attempt.footprint, active.day, ...
        attempt.mandatorySatisfied, sum(~daily.completed));
    attempt.developerPassed = campaign.developerMode && attempt.evaluation.passed;
    attempt.sustainabilityScore = attempt.evaluation.score;
    attempt.environmentalTarget = attempt.evaluation.targetDescription;
    if attempt.evaluation.passed
        attempt.productionStatus = 'Passed';
    else
        attempt.productionStatus = 'Retry';
    end
    if isempty(campaign.history)
        campaign.history = attempt;
    else
        % Older attempts keep empty values for fields added since they were saved.
        missing = setdiff(fieldnames(attempt), fieldnames(campaign.history));
        for k = 1:numel(missing)
            [campaign.history.(missing{k})] = deal([]);
        end
        campaign.history(end + 1) = orderfields(attempt, campaign.history);
    end
    campaign.activeAttempt = [];
    campaign = progress(campaign);
end

function campaign = progress(campaign)
    report = ecomaxx_campaign_report(campaign.history);
    campaign.completed = report.bestAttemptIndex > 0;
    campaign.unlocked = [true campaign.completed(1:end-1)] | campaign.completed;
    campaign.developerCompleted = campaign.developerMode && report.completed;
end

function campaign = abandonAttempt(campaign, attemptId)
    if ~isempty(campaign.activeAttempt) && campaign.activeAttempt.id == attemptId
        campaign.activeAttempt = [];
    end
end
