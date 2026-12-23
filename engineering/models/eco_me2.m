function M = eco_me2()
% Shared water calculations adapted from ME2 report/code PDF.
C = eco_constants();
M.constants = C;
M.shower = @(minutes) flow(C.showerFlowLMin,minutes);
M.sink = @(minutes) flow(C.sinkFlowLMin,minutes);
M.toiletDay = @(flushes) toilet(flushes,C);
M.dishwashing = @(methodID) dish(methodID,C);
M.pasta = @(kg) pasta(kg,C);
M.rice = @(kg) rice(kg,C);
M.foodPrep = @(sessions) prep(sessions,C);
M.washer = @(cycles) washer(cycles,C);
M.drink = @(drinkID,fillID) drink(drinkID,fillID,C);
end

function L = flow(q,t)
eco_check(q,'flow L/min'); eco_check(t,'minutes'); L=q*t;
end
function L = toilet(n,C)
eco_check(n,'flushes',true); L=C.flushL*max(C.minimumFlushes,n);
end
function L = dish(id,C)
eco_check(id,'dish method',true);
if ~ismember(id,1:3), error('Ecomaxx:InvalidInput','Dish method must be 1..3.'); end
L=C.dishReferenceL(id)*C.dishSettings/C.dishReferenceSettings;
end
function L = pasta(kg,C)
eco_check(kg,'dry pasta kg'); L=C.pastaLPerKg*kg;
end
function L = rice(kg,C)
eco_check(kg,'dry rice kg'); L=C.riceRatio*(kg*1000/C.riceCupMassG)*C.riceCupL;
end
function L = prep(n,C)
eco_check(n,'prep sessions',true); L=n*C.prepBasinL;
end
function L = washer(n,C)
eco_check(n,'washer cycles',true); L=n*C.washerL;
end
function R = drink(d,f,C)
eco_check(d,'drink ID',true); eco_check(f,'fill ID',true);
if ~ismember(d,1:2) || ~ismember(f,1:3)
    error('Ecomaxx:InvalidInput','Drink ID 1..2 and fill ID 1..3 required.');
end
R.directWaterL=C.kettleFillL(f);
R.usedWaterL=C.drinkCupL(d);
R.excessWaterL=R.directWaterL-R.usedWaterL;
R.lifecycleWaterL=C.drinkFootprintL(d);
R.foodCarbonKgCO2e=C.drinkDryMassKg(d)*C.drinkCarbonKgPerKg(d);
if R.excessWaterL < 0, error('Ecomaxx:InvalidInput','Fill below cup size.'); end
end
