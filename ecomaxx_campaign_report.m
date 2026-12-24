function report = ecomaxx_campaign_report(history)
    % Adapt scored history without recalculating a finished attempt.
    pairs = struct('evaluation', {}, 'result', {});
    historyIndices = [];
    for k = 1:numel(history)
        a = history(k);
        if ~all(isfield(a, {'day','attemptId','evaluation','footprint'})) || ...
                ~all(isfield(a.evaluation, {'day','passed','score','star','rank','dataValid'})) || ...
                ~isequal(a.evaluation.day,a.day) || ~isequal(a.evaluation.dataValid,true) || ...
                ~isfield(a.footprint,'dataComplete') || ~isequal(a.footprint.dataComplete,true)
            continue
        end
        pairs(end+1) = struct('evaluation',a.evaluation,'result',a.footprint); %#ok<AGROW>
        historyIndices(end+1) = k; %#ok<AGROW>
    end
    report = eco_campaign_summary(pairs);
    selected = report.bestAttemptIndex > 0;
    indices = report.bestAttemptIndex(selected);
    report.attemptIds = nan(1,7);
    report.bestAttemptIndex(selected) = historyIndices(indices);
    report.ranks = repmat({'Unavailable'},1,7);
    for day = find(selected)
        attempt = history(report.bestAttemptIndex(day));
        report.attemptIds(day) = attempt.attemptId;
        report.ranks{day} = attempt.evaluation.rank;
    end
end
