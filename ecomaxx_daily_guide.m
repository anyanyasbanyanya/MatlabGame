function guide = ecomaxx_daily_guide(attempt)
    guide.title = sprintf('Day %d footprint', attempt.day);
    guide.labels = {'Electricity (kWh)', 'Direct water (L)', ...
        'Lifecycle water (L)', 'Total carbon (kg CO2e)'};
    guide.initial = 1;
    guide.values = nan(1,4);
    guide.amounts = cell(1,4);
    day = [];
    if isfield(attempt, 'footprint')
        day = attempt.footprint;
    end
    if isempty(day) || ~day.dataComplete
        reason = 'No complete footprint was saved for this attempt.';
        if isstruct(day) && isfield(day, 'reason')
            reason = day.reason;
        end
        guide.text = repmat({['Unavailable. ' reason]},1,4);
        return
    end
    guide.values = [day.energyKWh day.directWaterL day.lifecycleWaterL day.carbonKgCO2e];
    b = day.breakdown;
    action = b(1:numel(day.events));
    passive = b(numel(action)+1:end);
    passiveLabels = {passive.label};
    [~, idx] = ismember({'refrigerator','lighting','microwave_standby', ...
        'tv_standby','computer_standby'}, passiveLabels);
    guide.amounts{1} = [sum([action.energyKWh]) passive(idx).energyKWh];
    topup = passive(strcmp(passiveLabels, 'toilet_baseline_topup'));
    guide.amounts{2} = [sum([action.directWaterL]) topup.directWaterL];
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
