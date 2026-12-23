function test_eco_reference_csv()
% Compare full-precision model results to the independent handoff fixture.
root = fileparts(fileparts(mfilename('fullpath')));
file = fopen(fullfile(root, 'data', 'reference_scenarios.csv'), 'r');
assert(file >= 0, 'Cannot open reference_scenarios.csv');
cleanup = onCleanup(@() fclose(file));
rows = textscan(file, ['%s' repmat('%f', 1, 17)], 'Delimiter', ',', 'HeaderLines', 1);
assert(isequal(rows{1}, {'Low'; 'Typical'; 'High'}));
expected = [rows{2:end}];
days = eco_reference();
for i = 1:numel(days)
    d = days(i);
    results = arrayfun(@(n) eco_score(d, n, true), 1:7);
    actual = [d.energyKWh, d.directWaterL, d.lifecycleWaterL, ...
        d.transportCarbonKgCO2e, d.foodCarbonKgCO2e, d.carbonKgCO2e, ...
        d.controllableApplianceKWh, d.electricityCarbonKgCO2e, ...
        d.activityMinutes, results(1).score, results.passed];
    assert(all(abs(expected(i,:) - actual) < 1e-8), ...
        'Reference CSV mismatch for %s.', rows{1}{i});
end
disp('All three reference profiles matched the CSV (51 numerical values).');
end
