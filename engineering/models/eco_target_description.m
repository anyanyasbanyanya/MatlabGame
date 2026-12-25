function description = eco_target_description(day, C)
    water = sprintf('Direct water <= %g L', C.moderateTierMax(2));
    electricity = sprintf('Electricity <= %g kWh', C.moderateTierMax(1));
    transport = sprintf('Transport <= %g kg CO2e', C.moderateTierMax(4));
    targets = {sprintf('Overall score >= %g', C.day1Score), water, electricity, ...
        transport, sprintf('Controllable appliance energy <= %g kWh', C.applianceTargetKWh), ...
        [electricity ' AND ' water ' AND ' transport], sprintf('Overall score >= %g', C.day7Score)};
    description = targets{day};
end
