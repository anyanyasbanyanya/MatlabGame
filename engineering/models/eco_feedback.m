function F=eco_feedback(D)
% Quantified counterfactuals for selected actions. Not additive if alternatives
% overlap. Negative quantities (trade-offs) are preserved, not hidden.
C=eco_constants(); M=eco_me1();
F=struct('trigger',{},'message',{},'energySavingKWh',{},'directWaterSavingL',{}, ...
    'lifecycleWaterSavingL',{},'carbonSavingKgCO2e',{});
if ~isstruct(D)||~isfield(D,'dataComplete')||~isequal(D.dataComplete,true), return; end
for i=1:numel(D.events)
    a=D.events(i); b=[]; message=''; standby=0;
    switch a.kind
        case 'shower'
            if a.choice>5, b=eco_event('shower',5); message='Consider a shorter five-minute shower.'; end
        case 'kettle'
            if a.choice(2)>1, b=eco_event('kettle',[a.choice(1) 1]); message='Boil only the minimum water needed.'; end
        case 'dishwashing'
            if a.choice>1, b=eco_event('dishwashing',1); message='Use a basin for this dishwashing load.'; end
        case {'commute_out','commute_return'}
            if a.choice~=3, b=eco_event(a.kind,3,a.location); message='Consider walking if the extra travel time permits attendance.'; end
        case {'tv','computer'}
            if a.choice>30
                b=eco_event(a.kind,30); message='Reduce this optional device session to 30 minutes.';
                standby=M.activeEnergy(C.standbyW.(a.kind),a.durationMinutes-b.durationMinutes);
            end
        case {'breakfast','lunch','dinner'}
            if a.choice==6
                b=eco_event(a.kind,3,a.location);
                message='Compare the tomato pasta option with the beef burger (different ingredients and preparation).';
            end
    end
    if ~isempty(b)
        F(end+1)=struct('trigger',a.kind,'message',message, ...
            'energySavingKWh',a.energyKWh-b.energyKWh-standby, ...
            'directWaterSavingL',a.directWaterL-b.directWaterL, ...
            'lifecycleWaterSavingL',a.lifecycleWaterL-b.lifecycleWaterL, ...
            'carbonSavingKgCO2e',a.carbonKgCO2e-b.carbonKgCO2e-M.gridCarbon(standby)); %#ok<AGROW>
    end
end
end
