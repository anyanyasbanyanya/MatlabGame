function detail = ecomaxx_log_footprint(entry)
    % Format only committed measurements, including zero and legacy missing values.
    fields = {'energyKWh', 'waterLitres', 'lifecycleWaterL', 'carbonKgCO2e'};
    labels = {'Electricity (kWh)', 'Direct water (L)', ...
              'Lifecycle water (L)', 'Total carbon (kg CO2e)'};
    detail = cell(size(fields));
    for k = 1:numel(fields)
        value = 'Pending';
        if isfield(entry, fields{k})
            measured = entry.(fields{k});
            if isnumeric(measured) && isscalar(measured) && isfinite(measured)
                value = sprintf('%.6g', measured);
            end
        end
        detail{k} = sprintf('%s: %s', labels{k}, value);
    end
end
