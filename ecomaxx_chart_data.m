function [values, heading] = ecomaxx_chart_data(attempts, report)
    % Rows are daily scenarios or campaign days. Keep pending days as gaps.
    if nargin == 1
        values = [];
        heading = 'Daily footprint unavailable. No valid footprint was saved.';
        if ~isfield(attempts,'footprint'), return; end
        d = attempts.footprint;
        player = metrics(d);
        if any(isnan(player)), return; end

        reference = eco_reference();
        values = [metrics(reference(1)); metrics(reference(2)); metrics(reference(3)); player];
        heading = sprintf('Day %d footprint',attempts.day);
        if ~d.requiredActionsPresent || ~attempts.mandatorySatisfied
            heading = {[heading ' - Incomplete routine'], ...
                'Lower consumption does not mean the daily routine was completed.'};
        end
        return
    end

    selected = report.bestAttemptIndex;
    heading = 'Best successful attempt per day';
    if ~any(selected)
        values = [];
        heading = 'No successful attempts yet. Pass a day to see weekly charts.';
        return
    end
    values = nan(7,5);
    values(:,5) = report.bestScores(:);
    for day = find(selected)
        values(day,1:4) = metrics(attempts(selected(day)).footprint);
    end
    if any(isnan(values(:,1)))
        heading = {heading,'Gaps indicate pending days or unavailable footprint data.'};
    end
end

function row = metrics(d)
    row = nan(1,4);
    fields = {'energyKWh','directWaterL','lifecycleWaterL','carbonKgCO2e'};
    if ~isstruct(d) || ~isscalar(d) || ~isfield(d,'dataComplete') || ...
            ~isequal(d.dataComplete,true) || ~all(isfield(d,fields))
        return
    end
    for k = 1:4
        value = d.(fields{k});
        if ~isnumeric(value) || ~isscalar(value) || ~isreal(value) || ~isfinite(value) || value < 0
            row(:) = NaN;
            return
        end
        row(k) = value;
    end
end
