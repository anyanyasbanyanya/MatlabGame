function view = ecomaxx_dashboard_data(attempt, guide)
    % Keep display rounding separate from bar lengths and recorded outcomes.
    profiles = eco_reference();
    typical = profiles(2);
    view.typical = [typical.energyKWh typical.directWaterL typical.lifecycleWaterL typical.carbonKgCO2e];
    view.fractions = guide.values ./ view.typical;
    invalid = ~isfinite(view.fractions) | view.fractions < 0 | view.typical <= 0;
    view.fractions(invalid) = NaN;
    view.above = view.fractions > 1;
    view.fractions(view.above) = 1;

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

function label = scoreText(value)
    number = regexprep(sprintf('%.2f',value),'\.?0+$','');
    label = [number ' / 100'];
end
