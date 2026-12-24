function guide = ecomaxx_daily_guide(attempt)
    guide.title = sprintf('Day %d footprint', attempt.day);
    guide.labels = {'Electricity (kWh)', 'Direct water (L)', ...
        'Lifecycle water (L)', 'Total carbon (kg CO2e)'};
    guide.initial = 1;
    guide.values = nan(1,4);
    guide.amounts = cell(1,4);
    reason = 'No complete footprint was saved for this attempt.';
    if ~isfield(attempt,'footprint') || isempty(attempt.footprint) || ~attempt.footprint.dataComplete
        if isfield(attempt,'footprint') && isstruct(attempt.footprint) && isfield(attempt.footprint,'reason')
            reason = attempt.footprint.reason;
        end
        guide.text = repmat({['Unavailable. ' reason]},1,4);
        return
    end
    day = attempt.footprint;
    guide.values = [day.energyKWh day.directWaterL day.lifecycleWaterL day.carbonKgCO2e];
    b = day.breakdown;
    action = b(1:numel(day.events));
    passive = b(numel(action)+1:end);
    [~, idx] = ismember({'refrigerator','lighting','microwave_standby', ...
        'tv_standby','computer_standby'}, {passive.label});
    guide.amounts{1} = [sum([action.energyKWh]) passive(idx).energyKWh];
    guide.amounts{2} = [sum([action.directWaterL]) passive(strcmp({passive.label},'toilet_baseline_topup')).directWaterL];
    ingredients = ismember({action.label},{'kettle','breakfast','lunch','dinner'});
    guide.amounts{3} = [action(ingredients).lifecycleWaterL];
    guide.amounts{4} = [day.electricityCarbonKgCO2e day.foodCarbonKgCO2e day.transportCarbonKgCO2e];
    names = {{'Logged actions','Refrigerator (24 h)','Four LEDs (24 h)', ...
        'Microwave standby outside active use','TV standby outside active use', ...
        'Desktop standby outside active use'}, {'Logged water use','Toilet baseline top-up'}, ...
        {}, {'Electricity','Food and drinks','Transport'}};
    for k = find(ingredients)
        name = action(k).label;
        if isfield(attempt.activityLog,'option')
            name = sprintf('%s - %s',name,attempt.activityLog(k).option);
        end
        names{3}{end+1} = name;
    end
    units = {'kWh','L','L','kg CO2e'};
    for k = 1:4
        lines = cell(size(names{k}));
        for j = 1:numel(lines)
            lines{j} = sprintf('%s: %.6g %s',names{k}{j},guide.amounts{k}(j),units{k});
        end
        if isempty(lines), lines = {'No meals or drinks recorded.'}; end
        guide.text{k} = strjoin(lines, newline);
    end
end
