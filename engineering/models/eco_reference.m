function [reference, events, matrix] = eco_reference()
% Recalculate all three reference profiles from the SAME action functions.
% Rows low, typical, high. Columns E, direct L, lifecycle L, transport, food.
for i=1:3
    sh=[5 10 20]; breakfast=[2 1 1]; lunch=[3 4 6]; dinner=[1 3 5];
    transport=[3 2 1]; laptop=[0 30 60]; tv=[0 60 120];
    pc=[0 60 120]; mw=[0 3 5];
    a=eco_event('shower',sh(i));
    a(end+1)=eco_event('breakfast',breakfast(i));
    a(end+1)=eco_event('commute_out',transport(i));
    a(end+1)=eco_event('class',laptop(i),'campus');
    a(end+1)=eco_event('lunch',lunch(i),'campus');
    a(end+1)=eco_event('commute_return',transport(i),'campus');
    a(end+1)=eco_event('dinner',dinner(i));
    for n=1:i
        a(end+1)=eco_event('kettle',[1 i]); %#ok<AGROW>
    end
    for n=1:4
        a(end+1)=eco_event('toilet',1); %#ok<AGROW>
    end
    for n=1:2
        a(end+1)=eco_event('sink',i); %#ok<AGROW>
    end
    a(end+1)=eco_event('dishwashing',i);
    if tv(i)>0, a(end+1)=eco_event('tv',tv(i)); end
    if pc(i)>0, a(end+1)=eco_event('computer',pc(i)); end
    if mw(i)>0, a(end+1)=eco_event('microwave',mw(i)); end
    if i==3, a(end+1)=eco_event('washer',1); end
    reference(i)=eco_daily(a,true); %#ok<AGROW>
    events{i}=a; %#ok<AGROW>
    D=reference(i);
    matrix(i,:)=[D.energyKWh D.directWaterL D.lifecycleWaterL D.transportCarbonKgCO2e D.foodCarbonKgCO2e]; %#ok<AGROW>
end
end
