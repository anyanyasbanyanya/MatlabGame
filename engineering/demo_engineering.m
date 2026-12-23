function demo_engineering()
% Run from package root: addpath('models','tests'); demo_engineering
[D,~,~]=eco_reference(); names={'Low','Typical','High'};
fprintf('Profile       kWh     Direct L     Life L    Transport kg    Food kg    Total kg    Score\n');
for i=1:3
    r=D(i); s=eco_score(r,1,true);
    fprintf('%-8s %9.3f %11.3f %10.3f %15.3f %10.3f %11.3f %8.1f\n', ...
        names{i},r.energyKWh,r.directWaterL,r.lifecycleWaterL,r.transportCarbonKgCO2e,r.foodCarbonKgCO2e,r.carbonKgCO2e,s.score);
end
fprintf('\nDaily target matrix (1=pass assuming responsibilities met):\n');
for i=1:3
    p=false(1,7);
    for d=1:7, s=eco_score(D(i),d,true); p(d)=s.passed; end
    fprintf('%-8s ',names{i}); fprintf('%d ',p); fprintf('\n');
end
end
