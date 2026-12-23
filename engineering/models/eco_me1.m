function M = eco_me1()
% Standalone energy/carbon functions. Not a drop-in replacement of old ME1 API.
C = eco_constants();
M.constants = C;
M.activeEnergy = @active;
M.standbyEnergy = @standby;
M.waterHeat = @heat;
M.transport = @transport;
M.gridCarbon = @(energy) grid(energy,C);
M.fridge = @(days) fridge(days,C);
M.lighting = @(days) lighting(days,C);
M.kettle = @(litres) heat(litres,C.inletC,C.kettleFinalC,C.kettleEfficiency,C);
M.shower = @(litres) heat(litres,C.inletC,C.showerFinalC,C.showerEfficiency,C);
end

function E = active(powerW, minutes)
eco_check(powerW,'power W'); eco_check(minutes,'minutes');
E = powerW*minutes/60000;
end

function E = standby(powerW, activeMinutes)
C = eco_constants();
eco_check(activeMinutes,'active minutes');
if activeMinutes > C.minutesPerDay
    error('Ecomaxx:InvalidInput','Active minutes exceed one accounting day.');
end
E = active(powerW,C.minutesPerDay-activeMinutes);
end

function E = heat(litres, startC, endC, efficiency, C)
if nargin < 5, C = eco_constants(); end
eco_check(litres,'water L');
eco_check(startC,'start C'); eco_check(endC,'end C'); eco_check(efficiency,'efficiency');
if endC < startC || efficiency <= 0 || efficiency > 1
    error('Ecomaxx:InvalidInput','Invalid heating temperatures or efficiency.');
end
E = litres*C.waterDensityKgPerL*C.waterCpKJPerKgK*(endC-startC)/(3600*efficiency);
end

function kg = transport(modeID, distanceKm)
C = eco_constants();
eco_check(modeID,'transport ID',true); eco_check(distanceKm,'distance km');
if ~ismember(modeID,1:3)
    error('Ecomaxx:InvalidInput','Transport IDs are 1=car, 2=bus, 3=walk.');
end
kg = distanceKm*C.transportKgPerPassengerKm(modeID);
end

function kg = grid(E,C)
eco_check(E,'energy kWh'); kg = E*C.gridKgPerKWh;
end

function E = fridge(days,C)
eco_check(days,'days',true); E = C.fridgeAnnualKWh/365*days;
end

function E = lighting(days,C)
eco_check(days,'days',true);
E = active(sum(C.bulbsByRoom)*C.ledW,C.minutesPerDay)*days;
end
