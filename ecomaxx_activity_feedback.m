function lines = ecomaxx_activity_feedback(entry)
    % Format the accepted apartment activity from its committed log row.
    summary = ecomaxx_option_label(entry.option, entry.durationMinutes);
    ids = ecomaxx_ids();
    if entry.activityId == ids.interaction.shower && strcmp(entry.engineeringStatus, 'calculated')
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
