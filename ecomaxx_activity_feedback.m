function lines = ecomaxx_activity_feedback(entry)
    % Format the accepted apartment activity from its committed log row.
    summary = sprintf('%s (%d min)', entry.option, entry.durationMinutes);
    ids = ecomaxx_ids();
    if entry.activityId == ids.interaction.shower && strcmp(entry.engineeringStatus, 'calculated')
        lines = {['One shower - ' summary], ...
            sprintf('Direct water: %.1f L', entry.waterLitres), ...
            sprintf('Heating electricity: %.4f kWh', entry.energyKWh), ...
            sprintf('Electricity-related carbon: %.4f kg CO2e', entry.carbonKgCO2e)};
    else
        lines = {summary, 'Engineering results: In development'};
    end
end
