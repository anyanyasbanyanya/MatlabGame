function report = ecomaxx_campaign_report(history)
    % Adapt scored history without recalculating a finished attempt.
    pairs = struct('evaluation', {}, 'result', {});
    historyIndices = [];
    attemptFields = {'day', 'attemptId', 'evaluation', 'footprint'};
    scoreFields = {'day', 'passed', 'score', 'star', 'rank', 'dataValid'};
    for k = 1:numel(history)
        attempt = history(k);
        if ~all(isfield(attempt, attemptFields))
            continue
        end
        score = attempt.evaluation;
        if ~all(isfield(score, scoreFields)) || ~isequal(score.day, attempt.day) || ...
                ~isequal(score.dataValid, true)
            continue
        end
        footprint = attempt.footprint;
        if ~isfield(footprint, 'dataComplete') || ~isequal(footprint.dataComplete, true)
            continue
        end
        pairs(end + 1) = struct('evaluation', score, 'result', footprint); %#ok<AGROW>
        historyIndices(end + 1) = k; %#ok<AGROW>
    end

    report = eco_campaign_summary(pairs);
    selected = report.bestAttemptIndex > 0;
    report.attemptIds = nan(1,7);
    report.ranks = repmat({'Unavailable'},1,7);
    for day = find(selected)
        % The summary indexes only the attempts that survived filtering.
        pairIndex = report.bestAttemptIndex(day);
        report.bestAttemptIndex(day) = historyIndices(pairIndex);
        attempt = history(report.bestAttemptIndex(day));
        report.attemptIds(day) = attempt.attemptId;
        report.ranks{day} = attempt.evaluation.rank;
    end
end
