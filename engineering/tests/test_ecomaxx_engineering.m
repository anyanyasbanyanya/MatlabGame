function test_ecomaxx_engineering()
% Run after addpath('models','tests') from handoff root.
% Assertions are expected results, not evidence of executed MATLAB tests.
C=eco_constants(); M=eco_me1(); W=eco_me2();
near(M.fridge(1),200/365); near(M.lighting(1),.96);
near(M.activeEnergy(120,120),.24); near(M.activeEnergy(1000,3),.05);
near(M.activeEnergy(0,0),0); near(M.standbyEnergy(3,60),.069);
near(M.transport(1,2.5),.425); near(M.transport(2,2.5),.26); near(M.transport(3,2.5),0);
near(M.transport(1,0),0);
near(W.shower(5),39.5); near(W.sink(3),11.4); near(W.toiletDay(0),24); near(W.toiletDay(6),36);
near(W.dishwashing(1),7.5); near(W.dishwashing(2),9.5); near(W.dishwashing(3),35.625);
near(W.pasta(.085),.85); near(W.rice(.075),.202702702702703);
near(M.shower(39.5),.9185944444444445);
k=eco_event('kettle',[1 1]); near(k.energyKWh,.027359477124183); assert(k.durationMinutes==1);
k=eco_event('kettle',[2 3]); near(k.directWaterL,1.7); near(k.lifecycleWaterL,140);
near(k.foodCarbonKgCO2e,.168); assert(k.durationMinutes==6);
k=eco_event('kettle',[1 2]); assert(k.durationMinutes==2);
w=eco_event('washer',1); near(w.energyKWh,.5); near(w.directWaterL,45); assert(w.durationMinutes==174);
cl=eco_event('class',30,'campus'); near(cl.energyKWh,.0325); assert(cl.durationMinutes==60);
% Standalone engineering models still support every appliance duration.
for kind = {'stove', 'oven'}
    if strcmp(kind{1}, 'stove')
        minutes = [5 10 15 25 30]; powerKW = 1.5;
    else
        minutes = [15 30 45 60]; powerKW = 1.2;
    end
    opts = eco_options(kind{1});
    near([opts.choice], minutes);
    for duration = minutes
        event = eco_event(kind{1}, duration);
        near(event.durationMinutes, duration);
        near(event.energyKWh, powerKW * duration / 60);
        near(event.electricityCarbonKgCO2e, powerKW * duration / 60 * .5);
    end
end
opts=eco_options('shower'); near([opts.durationMinutes],[5 10 20]);
opts=eco_options('kettle'); near([opts.durationMinutes],[1 2 6 1 2 6]);
opts=eco_options('lunch','campus'); assert(numel(opts)==6); near([opts.durationMinutes],15*ones(1,6));
meals=eco_meals();
near([meals.energyKWh],[0 .125 .375 .625 .9 .375]);
near([meals.directWaterL],[5 0 5.85 5.202702702702703 5 5]);
near([meals.lifecycleWaterL],[348 434 188.5 730 312.5 1662]);
near([meals.foodCarbonKgCO2e],[1.3212 .5926 .44695 1.40025 1.309 10.2826]);
b=eco_event('lunch',5,'campus'); assert(b.durationMinutes==15); near(b.energyKWh,.9);
b=eco_event('dinner',5); assert(b.durationMinutes==55);
[D,E,A]=eco_reference();
expected=[3.19389912704808 89.7 1000.5 0 2.39595;
          5.20757644730952 144.9227027027 1326.5 .52 3.2388;
          8.72762298325723 305.525 2412.5 .85 13.0184];
near(A,expected);
near([D.carbonKgCO2e],[3.99289956352404 6.36258822365476 18.2322114916286]);
near([D.controllableApplianceKWh],[.767359477124183 1.86244235294118 3.5453]);
for i=1:3
    near(D(i).energyKWh,sum([D(i).breakdown.energyKWh]));
    near(D(i).directWaterL,sum([D(i).breakdown.directWaterL]));
    near(D(i).carbonKgCO2e,sum([D(i).breakdown.carbonKgCO2e]));
    near(D(i).carbonKgCO2e,D(i).energyKWh*C.gridKgPerKWh+D(i).foodCarbonKgCO2e+D(i).transportCarbonKgCO2e);
end
for d=1:7
    s=eco_score(D(1),d,true); near(s.score,100); assert(s.passed&&s.star);
    s=eco_score(D(2),d,true); near(s.score,70); assert(s.passed==(d~=7));
    s=eco_score(D(3),d,true); near(s.score,0); assert(~s.passed);
    s=eco_score(D(1),d,false); assert(~s.passed);
end
S=eco_score(eco_daily(E{1},false),1,true); assert(~S.passed&&isnan(S.score));
bad=D(1); bad.directWaterL=NaN; S=eco_score(bad,1,true); assert(~S.passed&&isnan(S.score));
bad=D(1); bad.directWaterL=Inf; S=eco_score(bad,2,true); assert(~S.passed);
% First four logged flushes and no logged flushes have the same baseline.
empty=eco_daily(struct([]),true); near(empty.directWaterL,24);
assert(~eco_score_bool(empty));
a=E{1}; a(strcmp({a.kind},'toilet'))=[];
near(eco_daily_water(a),D(1).directWaterL);
a=[E{1} eco_event('toilet',1)]; near(eco_daily_water(a),D(1).directWaterL+6);
% Invalid inputs and timer mismatch.
mustError(@() M.activeEnergy(100,-1));
mustError(@() M.activeEnergy(NaN,1));
mustError(@() M.transport(4,2.5));
mustError(@() M.transport(1,Inf));
mustError(@() eco_event('kettle',[1 0]));
mustError(@() eco_event('shower',7));
mustError(@() eco_event('unknown',1));
mustError(@() eco_event('class',30,'home'));
bad=E{1}; bad(1).durationMinutes=10; mustError(@() eco_daily(bad,true));
bad=[E{1} eco_event('breakfast',1)]; mustError(@() eco_daily(bad,true));
P=eco_period(D(2),7); near(P.energyKWh,7*D(2).energyKWh); assert(P.days==7);
P=eco_period(D); near(P.directWaterL,sum([D.directWaterL]));
P=eco_period(eco_daily(E{1},false),7); assert(~P.dataComplete&&isnan(P.energyKWh));
F=eco_feedback(D(3)); assert(~isempty(F)); assert(any(strcmp({F.trigger},'shower')));
for d=1:7
    Atempt(d).result=D(1); Atempt(d).evaluation=eco_score(D(1),d,true); %#ok<AGROW>
end
later.result=D(2); later.evaluation=eco_score(D(2),1,true);
R=eco_campaign_summary([Atempt later]);
assert(R.completed&&R.starCount==7&&strcmp(R.rank,'Gold')); near(R.score,100);
near(R.weeklyTotals.energyKWh,7*D(1).energyKWh);
R=eco_campaign_summary(Atempt(1)); assert(~R.completed&&isnan(R.score));
fprintf('All Ecomaxx standalone engineering assertions passed.\n');
end
function near(x,y)
assert(isequal(size(x),size(y)) && all(abs(x(:)-y(:))<1e-8),'Numerical mismatch.');
end
function mustError(f)
threw=false;
try, f(); catch, threw=true; end
assert(threw,'Expected validation error.');
end
function y=eco_daily_water(a)
D=eco_daily(a,true); y=D.directWaterL;
end
function passed=eco_score_bool(D)
S=eco_score(D,1,true); passed=S.passed;
end
