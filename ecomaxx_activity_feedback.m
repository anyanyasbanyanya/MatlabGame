function lines = ecomaxx_activity_feedback(entry, activity)
    % Format the accepted activity from its committed log row.
    summary = ecomaxx_option_label(entry.option, entry.durationMinutes);
    ids = ecomaxx_ids();
    if entry.activityId < 0 && strcmp(entry.engineeringStatus, 'calculated')
        if nargin < 2
            activity = ecomaxx_resolve_activity(ecomaxx_daily_config(), entry.activityId);
        end
        if ~isempty(activity) && ismember(activity.kind, {'commute_out', 'commute_return'})
            lines = {sprintf('%s - one way (%d min)', entry.option, entry.durationMinutes), ...
                sprintf('Transport carbon: %.3f kg CO2e', entry.transportCarbonKgCO2e)};
            return
        elseif ~isempty(activity) && strcmp(activity.kind, 'class')
            lines = {summary, sprintf('Laptop electricity: %g kWh', entry.energyKWh), ...
                sprintf('Electricity-related carbon: %g kg CO2e', entry.electricityCarbonKgCO2e)};
            return
        end
        lines = {summary, sprintf('Electricity: %g kWh', entry.energyKWh), ...
            sprintf('Direct water: %g L', entry.waterLitres), ...
            sprintf('Lifecycle water: %g L', entry.lifecycleWaterL), ...
            sprintf('Total meal carbon: %g kg CO2e', entry.carbonKgCO2e)};
    elseif entry.activityId == ids.interaction.shower && strcmp(entry.engineeringStatus, 'calculated')
        lines = {['One shower - ' summary], ...
            sprintf('Direct water: %.1f L', entry.waterLitres), ...
            sprintf('Heating electricity: %.4f kWh', entry.energyKWh), ...
            sprintf('Electricity-related carbon: %.4f kg CO2e', entry.carbonKgCO2e)};
    elseif ismember(entry.activityId, [ids.interaction.microwave ids.interaction.tv ids.interaction.computer]) ...
            && strcmp(entry.engineeringStatus, 'calculated')
        activity = ecomaxx_activity(entry.activityId);
        lines = {[activity.name ' - ' summary], ...
            sprintf('Active electricity: %.4f kWh', entry.energyKWh), ...
            sprintf('Electricity-related carbon: %.4f kg CO2e', entry.carbonKgCO2e)};
    elseif ismember(entry.activityId, [ids.interaction.sink ids.interaction.toilet ...
            ids.interaction.kitchenSink ids.interaction.washer]) && strcmp(entry.engineeringStatus, 'calculated')
        activity = ecomaxx_activity(entry.activityId);
        lines = {[activity.name ' - ' summary], sprintf('Direct water: %g L', entry.waterLitres)};
        if entry.activityId == ids.interaction.washer
            lines{end + 1} = sprintf('Cycle electricity: %.2f kWh', entry.energyKWh);
            lines{end + 1} = sprintf('Electricity-related carbon: %.2f kg CO2e', entry.carbonKgCO2e);
        end
    else
        lines = {summary, 'Engineering results: In development'};
    end
end
