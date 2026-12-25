function view = ecomaxx_dashboard_data(attempt, guide)
    % Keep display rounding separate from bar lengths and recorded outcomes.
    if nargin == 1
        view = weeklyView(attempt);
        return
    end
    view = footprintView(guide.values,1);
    view.outcome = 'Unavailable';
    view.score = 'Unavailable';
    view.fraction = NaN;
    view.rank = 'Score unavailable';
    view.environmental = 'Unavailable';
    view.penalty = 'Unavailable';
    view.target = 'Target unavailable';
    view.description = eco_target_description(attempt.day,eco_constants());
    view.incomplete = ~attempt.mandatorySatisfied;
    view.actionsMissing = isfield(attempt,'footprint') && ...
        isfield(attempt.footprint,'requiredActionsPresent') && ~attempt.footprint.requiredActionsPresent;
    view.incomplete = view.incomplete || view.actionsMissing;
    if ~isfield(attempt,'evaluation') || isempty(attempt.evaluation), return; end

    s = attempt.evaluation;
    outcomes = {'Retry','Passed'};
    view.outcome = outcomes{1+s.passed};
    view.description = s.targetDescription;
    if ~s.dataValid || ~isfinite(s.score) || ~isfield(attempt,'footprint') || isempty(attempt.footprint)
        view.rank = 'Environmental data unavailable';
        return
    end
    view.score = scoreText(s.score);
    view.fraction = s.score / 100;
    view.rank = s.rank;
    if s.star, view.rank = [view.rank '   |   Star earned']; end
    targets = {'Target missed','Target met'};
    view.target = targets{1+s.targetMet};
    if isfield(s,'environmentalScore') && isfinite(s.environmentalScore)
        view.environmental = scoreText(s.environmentalScore);
    end
    if all(isfield(s,{'missingCount','responsibilityPenalty'})) && ...
            isfinite(s.missingCount) && isfinite(s.responsibilityPenalty)
        view.penalty = sprintf('%g%%',-100*s.responsibilityPenalty);
        if s.responsibilityPenalty == 0, view.penalty = '0%'; end
    end
end

function view = weeklyView(report)
    view = struct('score','Pending','fraction',NaN,'rank','Finish all seven days', ...
        'values',nan(1,4),'typical',nan(1,4),'fractions',nan(1,4),'above',false(1,4));
    if ~report.completed, return; end
    t = report.weeklyTotals;
    values = [t.energyKWh t.directWaterL t.lifecycleWaterL t.carbonKgCO2e];
    view = footprintView(values,numel(report.bestScores));
    view.score = scoreText(report.score);
    view.fraction = report.score / 100;
    view.rank = report.rank;
end

function view = footprintView(values,days)
    view.values = values;
    profiles = eco_reference();
    typical = profiles(2);
    view.typical = days * [typical.energyKWh typical.directWaterL typical.lifecycleWaterL typical.carbonKgCO2e];
    view.fractions = values ./ view.typical;
    invalid = ~isfinite(view.fractions) | view.fractions < 0 | view.typical <= 0;
    view.fractions(invalid) = NaN;
    view.above = view.fractions > 1;
    view.fractions(view.above) = 1;
end

function label = scoreText(value)
    number = regexprep(sprintf('%.2f',value),'\.?0+$','');
    label = [number ' / 100'];
end
