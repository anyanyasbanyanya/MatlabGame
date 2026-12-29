function R = eco_event(kind, choice, location)
% Convert ONE confirmed normalized action to an engineering result.
% Does not mutate game state. See docs/INTEGRATION.txt for the choice contract.
if nargin < 3, location='home'; end
if ~ischar(kind) || ~isrow(kind) || ~ischar(location) || ...
        ~any(strcmp(location,{'home','campus'}))
    error('Ecomaxx:InvalidInput','Use canonical character-vector kind and home/campus location.');
end
C=eco_constants(); M=eco_me1(); W=eco_me2();
R=struct('kind',kind,'choice',choice,'location',location,'durationMinutes',0, ...
    'energyKWh',0,'directWaterL',0,'lifecycleWaterL',0, ...
    'foodCarbonKgCO2e',0,'transportCarbonKgCO2e',0,'electricityCarbonKgCO2e',0,'carbonKgCO2e',0);
switch kind
    case {'shower', 'microwave', 'tv', 'computer', 'stove', 'oven'}
        homeOnly(location);
        option(choice, eco_minute_choices(kind));
        R.durationMinutes = choice;
        if strcmp(kind, 'shower')
            R.directWaterL = W.shower(choice);
            R.energyKWh = M.shower(R.directWaterL);
        else
            R.energyKWh = M.activeEnergy(C.powerW.(kind), choice);
        end
    case 'class'
        if ~strcmp(location,'campus'), error('Ecomaxx:InvalidLocation','Class requires campus.'); end
        option(choice, eco_minute_choices(kind));
        R.durationMinutes = C.classMinutes;
        R.energyKWh=M.activeEnergy(C.powerW.laptop,choice);
    case {'breakfast','lunch','dinner'}
        option(choice,1:6);
        if strcmp(kind,'lunch')
            if ~strcmp(location,'campus'), error('Ecomaxx:InvalidLocation','Lunch requires campus.'); end
        else
            homeOnly(location);
        end
        meals=eco_meals(); meal=meals(choice);
        R.durationMinutes=meal.homeMinutes;
        if strcmp(location,'campus'), R.durationMinutes=meal.campusMinutes; end
        R.energyKWh=meal.energyKWh; R.directWaterL=meal.directWaterL;
        R.lifecycleWaterL=meal.lifecycleWaterL; R.foodCarbonKgCO2e=meal.foodCarbonKgCO2e;
    case {'commute_out','commute_return'}
        option(choice,1:3);
        if strcmp(kind,'commute_out'), homeOnly(location);
        elseif ~strcmp(location,'campus'), error('Ecomaxx:InvalidLocation','Return requires campus.'); end
        R.durationMinutes=C.transportMinutes(choice);
        R.transportCarbonKgCO2e=M.transport(choice,C.tripKm);
    case 'kettle'
        homeOnly(location);
        if ~isnumeric(choice) || ~isreal(choice) || numel(choice)~=2
            error('Ecomaxx:InvalidInput','Kettle choice is [drinkID fillID].');
        end
        D=W.drink(choice(1),choice(2)); R.directWaterL=D.directWaterL;
        R.lifecycleWaterL=D.lifecycleWaterL; R.foodCarbonKgCO2e=D.foodCarbonKgCO2e;
        R.energyKWh=M.kettle(R.directWaterL);
        R.durationMinutes=ceil(R.energyKWh/(C.powerW.kettle/1000)*60);
    case 'washer'
        homeOnly(location); option(choice,1);
        R.durationMinutes=C.washerMinutes; R.directWaterL=W.washer(1); R.energyKWh=C.washerKWh;
    case 'toilet'
        option(choice,1); R.durationMinutes=1; R.directWaterL=C.flushL;
    case 'sink'
        option(choice, eco_minute_choices(kind));
        R.durationMinutes = choice;
        R.directWaterL = W.sink(choice);
    case 'dishwashing'
        homeOnly(location); option(choice,1:3);
        R.durationMinutes=5; R.directWaterL=W.dishwashing(choice);
    otherwise
        error('Ecomaxx:UnknownAction','Unknown or pending action: %s.',kind);
end
R.electricityCarbonKgCO2e=M.gridCarbon(R.energyKWh);
R.carbonKgCO2e=R.electricityCarbonKgCO2e+R.transportCarbonKgCO2e+R.foodCarbonKgCO2e;
end

function option(x,allowed)
eco_check(x,'choice',true);
if ~ismember(x,allowed), error('Ecomaxx:InvalidChoice','Choice is not supported.'); end
end
function homeOnly(location)
if ~strcmp(location,'home'), error('Ecomaxx:InvalidLocation','Action requires home.'); end
end
