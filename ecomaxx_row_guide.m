function guide = ecomaxx_row_guide(row, config)
    [event, activity] = ecomaxx_log_event(row, config);
    guide.title = 'Recorded activity';
    if ~isempty(activity), guide.title = activity.name; end
    if isfield(row,'option'), guide.title = [guide.title ' - ' row.option]; end
    guide.labels = {'Electricity (kWh)','Direct water (L)','Lifecycle water (L)','Total carbon (kg CO2e)'};
    guide.initial = 1;
    fields = {'energyKWh','waterLitres','lifecycleWaterL','carbonKgCO2e'};
    guide.values = nan(1,4);
    guide.text = repmat({'The detailed calculation is unavailable for this row.'},1,4);
    for k = 1:4
        if isfield(row,fields{k})
            v = row.(fields{k});
            if isnumeric(v) && isreal(v) && isscalar(v) && isfinite(v)
                guide.values(k) = v;
            end
        end
    end
    if isempty(event), return; end
    try
        model = eco_event(event.kind,event.choice,event.location);
    catch err
        if strcmp(err.identifier,'Ecomaxx:InvalidLocation'), return; end
        rethrow(err);
    end
    C = eco_constants();
    choice = event.choice;
    t = event.durationMinutes;
    kind = event.kind;
    explanation = {'This action uses no modeled electricity.', ...
        'This action uses no modeled tap water.', ...
        'No ingredient production water is allocated to this action.', ...
        'The carbon total includes the recorded electricity, dietary and travel emissions.'};
    switch kind
        case 'kettle'
            ingredients = {'tea leaves','coffee beans'};
            explanation{1} = sprintf('The kettle heats %g L of water from %g to %g degrees C.', ...
                model.directWaterL,C.inletC,C.kettleFinalC);
            explanation{2} = sprintf('You put %g L in the kettle.',model.directWaterL);
            explanation{3} = sprintf('%s The game estimates %g L as the water footprint of producing enough %s for one cup.', ...
                explanation{2},model.lifecycleWaterL,ingredients{choice(1)});
            guide.initial = 3;
        case {'breakfast','lunch','dinner'}
            meals = eco_meals();
            recipe = meals(choice);
            [~, ids] = ismember(recipe.ingredients,C.ingredientNames);
            lines = {'Estimated water used to produce this serving:'};
            for j = 1:numel(ids)
                name = recipe.ingredients{j};
                if ismember(name,{'pasta','rice'}), name = ['dry ' name]; end
                lines{end+1} = sprintf('%g g %s: %g L',recipe.massKg(j)*1000,name, ...
                    recipe.massKg(j)*C.ingredientWaterLPerKg(ids(j))); %#ok<AGROW>
            end
            explanation{3} = strjoin(lines,newline);
            explanation{2} = sprintf('The kitchen uses %g L to prepare this serving.',model.directWaterL);
            pasta = strcmp(recipe.ingredients,'pasta');
            if any(pasta)
                explanation{2} = sprintf('%s That includes %g L for prep and %g L for boiling pasta.', ...
                    explanation{2},C.prepBasinL,recipe.massKg(pasta)*C.pastaLPerKg);
            end
            explanation{1} = sprintf('Cooking is included in this meal: %g stove minutes and %g oven minutes.', ...
                recipe.stoveMinutes,recipe.ovenMinutes);
            guide.initial = 3;
        case {'sink','shower'}
            flow = C.sinkFlowLMin;
            if strcmp(kind,'shower')
                flow = C.showerFlowLMin;
                explanation{1} = sprintf('Electricity heats the shower water from %g to %g degrees C.',C.inletC,C.showerFinalC);
            end
            explanation{2} = sprintf('%g L/min for %g minutes gives %g L of tap water.',flow,t,model.directWaterL);
            guide.initial = 2;
        case {'computer','microwave','tv'}
            explanation{1} = sprintf('Active power is %g W for %g minutes. Standby is counted in the day total.',C.powerW.(kind),t);
        case 'class'
            explanation{1} = sprintf('The %g W laptop runs for %g minutes within the %g-minute class.',C.powerW.laptop,choice,t);
        case {'commute_out','commute_return'}
            explanation{4} = sprintf('%s: %g km at %g kg CO2e per passenger-km.', ...
                C.transportNames{choice},C.tripKm,C.transportKgPerPassengerKm(choice));
            guide.initial = 4;
        case 'dishwashing'
            explanation{2} = sprintf('Washing %g place settings with this method uses %g L in %g minutes.', ...
                C.dishSettings,model.directWaterL,t);
            guide.initial = 2;
        case 'toilet'
            explanation{2} = sprintf('One flush uses %g L and counts toward the daily baseline.',C.flushL);
            guide.initial = 2;
        case 'washer'
            explanation{1} = sprintf('One %g-minute eco cycle uses %g kWh.',t,C.washerKWh);
            explanation{2} = sprintf('One eco cycle uses %g L.',C.washerL);
            guide.initial = 2;
    end
    if ~ismember(kind,{'commute_out','commute_return'}) && ...
            all(isfield(row,{'electricityCarbonKgCO2e','foodCarbonKgCO2e','transportCarbonKgCO2e'}))
        parts = [row.electricityCarbonKgCO2e row.foodCarbonKgCO2e row.transportCarbonKgCO2e];
        if numel(parts)==3 && all(isfinite(parts)) && abs(sum(parts)-guide.values(4)) < C.tolerance
            explanation{4} = sprintf('Electricity: %.6g kg CO2e\nFood and drink: %.6g kg CO2e\nTransport: %.6g kg CO2e',parts);
        end
    end
    expected = [model.energyKWh model.directWaterL model.lifecycleWaterL model.carbonKgCO2e];
    matches = guide.values == expected;
    % The kettle explanation mentions both measured water quantities.
    if strcmp(kind,'kettle') && ~matches(2), matches(3) = false; end
    guide.text(matches) = explanation(matches);
end
