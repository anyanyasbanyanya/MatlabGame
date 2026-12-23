function meals = eco_meals()
% Six preset single servings; ingredient masses in kg (dry rice/pasta).
C=eco_constants(); M=eco_me1(); W=eco_me2();
massG=[100 40 100 0 0 0 0 0 0 0;
       80 0 0 100 0 0 0 0 0 0;
       0 0 150 0 85 0 0 0 0 0;
       0 0 0 0 0 75 100 150 0 0;
       0 50 0 0 0 0 0 0 250 0;
       80 0 100 0 0 0 0 0 0 100];
names={'Cheese & tomato sandwich','Scrambled eggs & bread','Tomato pasta', ...
       'Chicken & rice bowl','Baked potato & cheese','Beef burger'};
stove=[0 5 15 25 0 15]; oven=[0 0 0 0 45 0];
prep=[1 0 1 1 1 1];
for i=1:6
    m=massG(i,:)/1000;
    R.id=i; R.name=names{i}; R.ingredients=C.ingredientNames(m>0); R.massKg=m(m>0);
    R.stoveMinutes=stove(i); R.ovenMinutes=oven(i);
    R.homeMinutes=C.mealBaseMinutes+stove(i)+oven(i);
    R.campusMinutes=C.campusMealMinutes;
    R.energyKWh=M.activeEnergy(C.powerW.stove,stove(i))+M.activeEnergy(C.powerW.oven,oven(i));
    R.directWaterL=W.foodPrep(prep(i))+W.pasta(m(5))+W.rice(m(6));
    R.lifecycleWaterL=sum(m.*C.ingredientWaterLPerKg);
    R.foodCarbonKgCO2e=sum(m.*C.ingredientCarbonKgPerKg);
    R.electricityCarbonKgCO2e=M.gridCarbon(R.energyKWh);
    R.carbonKgCO2e=R.foodCarbonKgCO2e+R.electricityCarbonKgCO2e;
    meals(i)=R; %#ok<AGROW>
end
end
