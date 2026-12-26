function [lines, comparisons, minimumWarning] = ecomaxx_score_lines(attempt)
    comparisons = {'Actual unavailable'};
    minimumWarning = '';
    if ~isfield(attempt,'evaluation') || isempty(attempt.evaluation)
        lines = {'Score unavailable. Retry this day to record a scored attempt.'};
        return
    end
    s = attempt.evaluation;
    d = [];
    if isfield(attempt,'footprint'), d = attempt.footprint; end
    c = eco_constants();
    outcomes = {'Retry','Passed'};
    lines = {sprintf('Day %d   |   %s',attempt.day,outcomes{1+s.passed})};
    if s.dataValid && ~isempty(d)
        award = '';
        if s.star, award = '   |   Star earned'; end
        if all(isfield(s,{'missingCount','environmentalScore','responsibilityPenalty'})) && isfinite(s.missingCount)
            lines{end+1} = sprintf('Environmental score: %.12g / 100',s.environmentalScore);
            lines{end+1} = sprintf('Incomplete responsibilities: %d',s.missingCount);
            lines{end+1} = sprintf('Responsibility penalty: %.12g%%',100*s.responsibilityPenalty);
        end
        lines{end+1} = sprintf('Final score: %.12g / 100',s.score);
        lines{end+1} = ['Rank: ' s.rank award];
        categoryLines = cell(1,numel(s.categoryNames));
        for k = 1:numel(s.categoryNames)
            categoryLines{k} = sprintf('%s: %.12g / 100',s.categoryNames{k},s.categoryScores(k));
        end
        lines = [lines categoryLines];
        status = {'Missed','Met'};
        lines{end+1} = sprintf('Target %s: %s',lower(status{1+s.targetMet}),s.targetDescription);
        switch attempt.day
            case {1,7}
                actual = sprintf('Overall score %.12g points',s.score);
            case 2
                actual = sprintf('Direct water %.12g L',d.directWaterL);
            case 3
                actual = sprintf('Electricity %.12g kWh',d.energyKWh);
            case 4
                actual = sprintf('Transport %.12g kg CO2e',d.transportCarbonKgCO2e);
            case 5
                actual = sprintf('Controllable appliances %.12g kWh',d.controllableApplianceKWh);
            case 6
                names = {'Electricity','Direct water','Transport carbon'};
                units = {'kWh','L','kg CO2e'};
                values = [d.energyKWh d.directWaterL d.transportCarbonKgCO2e];
                limits = c.moderateTierMax([1 2 4]);
                comparisons = cell(1,3);
                for k = 1:3
                    met = values(k) <= limits(k)+c.tolerance;
                    comparisons{k} = sprintf('%s: %.12g %s (limit %g %s, %s)', ...
                        names{k},values(k),units{k},limits(k),units{k},lower(status{1+met}));
                end
        end
        if attempt.day ~= 6
            comparisons = {['Actual: ' actual]};
        end
        lines = [lines comparisons];
        if s.passed
            lines{end+1} = sprintf('All required actions and responsibilities complete. Daily minimum: %g points.',c.minimumScore);
        end
        if s.score < c.minimumScore-c.tolerance
            minimumWarning = sprintf('Below the daily minimum of %g points.',c.minimumScore);
            lines{end+1} = minimumWarning;
        end
        if ~d.requiredActionsPresent
            required = {'shower','breakfast','commute_out','class','lunch','commute_return','dinner'};
            labels = {'shower','breakfast','outbound commute','class','lunch','return commute','dinner'};
            recorded = {d.breakdown.label};
            lines{end+1} = ['Missing required actions: ' strjoin(labels(~ismember(required,recorded)),', ')];
        end
    else
        lines{end+1} = 'Score unavailable: incomplete environmental data.';
        lines{end+1} = ['Target: ' s.targetDescription ' | Actual unavailable'];
    end
    if ~s.responsibilitiesComplete
        missing = attempt.responsibilities(~[attempt.responsibilities.completed]);
        lines{end+1} = ['Missing responsibilities: ' strjoin({missing.label},', ')];
    end

    suggestions = eco_feedback(d);
    shown = {};
    for k = 1:numel(suggestions)
        tip = suggestions(k);
        if any(strcmp(shown,tip.message)), continue; end
        if isempty(shown), lines{end+1} = 'Next time'; end
        lines{end+1} = sprintf('%s: %s',strrep(tip.trigger,'_',' '),tip.message);
        values = [tip.energySavingKWh tip.directWaterSavingL tip.lifecycleWaterSavingL tip.carbonSavingKgCO2e];
        units = {'kWh','L direct water','L lifecycle water','kg CO2e'};
        savings = {};
        for j = find(values ~= 0)
            savings{end+1} = sprintf('%.4g %s',values(j),units{j}); %#ok<AGROW>
        end
        lines{end+1} = ['Savings per action: ' strjoin(savings,', ')];
        shown{end+1} = tip.message; %#ok<AGROW>
        if numel(shown) == 2, break; end
    end
end
