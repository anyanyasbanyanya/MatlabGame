function D = eco_daily(events, sourceComplete)
% Recompute canonical confirmed events. sourceComplete must be true ONLY
% after SE2 has mapped EVERY confirmed game action (no pending/unknown entries).
% No effect on game state. No hidden defaults for unperformed actions except
% documented refrigerator, lighting, standby and minimum toilet baseline.
if nargin < 2, sourceComplete=false; end
if ~islogical(sourceComplete) || ~isscalar(sourceComplete) || ~isstruct(events)
    error('Ecomaxx:InvalidInput','Events must be a struct array; completeness must be logical.');
end
C=eco_constants(); M=eco_me1();
fields={'energyKWh','directWaterL','lifecycleWaterL','foodCarbonKgCO2e','transportCarbonKgCO2e'};
B=struct('label',{},'energyKWh',{},'directWaterL',{},'lifecycleWaterL',{}, ...
    'foodCarbonKgCO2e',{},'transportCarbonKgCO2e',{},'electricityCarbonKgCO2e',{},'carbonKgCO2e',{});
actual=struct([]); minutes=0; showersKWh=0; flushes=0;
active=struct('microwave',0,'tv',0,'computer',0);
uniqueKinds={'breakfast','lunch','dinner','class','commute_out','commute_return'};
seen=zeros(1,numel(uniqueKinds));
for i=1:numel(events)
    e=events(i);
    if ~all(isfield(e,{'kind','choice','location','durationMinutes'}))
        error('Ecomaxx:MissingData','Incomplete normalized event.');
    end
    r=eco_event(e.kind,e.choice,e.location);
    eco_check(e.durationMinutes,'logged duration',true);
    if r.durationMinutes~=e.durationMinutes
        error('Ecomaxx:TimerMismatch','Logged duration disagrees with model for %s.',e.kind);
    end
    if isempty(actual), actual=r; else, actual(end+1)=r; end %#ok<AGROW>
    B(end+1)=row(r.kind,r.energyKWh,r.directWaterL,r.lifecycleWaterL,r.foodCarbonKgCO2e,r.transportCarbonKgCO2e,M); %#ok<AGROW>
    minutes=minutes+r.durationMinutes;
    if isfield(active,r.kind), active.(r.kind)=active.(r.kind)+r.durationMinutes; end
    if strcmp(r.kind,'shower'), showersKWh=showersKWh+r.energyKWh; end
    if strcmp(r.kind,'toilet'), flushes=flushes+1; end
    j=find(strcmp(r.kind,uniqueKinds));
    if ~isempty(j), seen(j)=seen(j)+1; end
end
if any(seen>1), error('Ecomaxx:DuplicateRoutine','One breakfast/lunch/dinner/class/outbound/return per day.'); end
if minutes>C.endMinute-C.startMinute
    error('Ecomaxx:TimerMismatch','Total activity minutes exceed the daily gameplay window.');
end
fridge=M.fridge(1); light=M.lighting(1);
B(end+1)=row('refrigerator',fridge,0,0,0,0,M);
B(end+1)=row('lighting',light,0,0,0,0,M);
devices=fieldnames(active);
for i=1:numel(devices)
    k=devices{i};
    B(end+1)=row([k '_standby'],M.standbyEnergy(C.standbyW.(k),active.(k)),0,0,0,0,M); %#ok<AGROW>
end
% Logged flushes already charged once; add only the unlogged allowance.
B(end+1)=row('toilet_baseline_topup',0,C.flushL*max(0,C.minimumFlushes-flushes),0,0,0,M);
for i=1:numel(fields)
    f=fields{i}; D.(f)=sum([B.(f)]);
end
D.electricityCarbonKgCO2e=M.gridCarbon(D.energyKWh);
D.carbonKgCO2e=D.electricityCarbonKgCO2e+D.foodCarbonKgCO2e+D.transportCarbonKgCO2e;
D.controllableApplianceKWh=max(0,D.energyKWh-fridge-light-showersKWh);
D.showerEnergyKWh=showersKWh;
D.activityMinutes=minutes;
D.events=actual;
D.breakdown=B;
D.dataComplete=sourceComplete;
D.requiredActionsPresent=all(seen==1) && any(strcmp({B.label},'shower'));
if sourceComplete, D.dataSource='model'; else, D.dataSource='partial'; end
end
function R=row(label,e,w,l,f,t,M)
g=M.gridCarbon(e);
R=struct('label',label,'energyKWh',e,'directWaterL',w,'lifecycleWaterL',l, ...
    'foodCarbonKgCO2e',f,'transportCarbonKgCO2e',t,'electricityCarbonKgCO2e',g,'carbonKgCO2e',f+t+g);
end
