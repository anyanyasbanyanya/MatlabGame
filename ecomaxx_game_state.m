function state = ecomaxx_game_state(startMinutes, config)
    % Start a single in-memory day. Player coordinates stay in playerState.
    if nargin == 0
        startMinutes = 7 * 60;
    end
    validateattributes(startMinutes, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'integer', '>=', 0, '<', 1440});
    if nargin < 2
        config = ecomaxx_daily_config();
    end
    if ~isdeployed
        projectPath = fileparts(mfilename('fullpath'));
        addpath(fullfile(projectPath, 'engineering', 'models'));
    end
    state.config = config;
    state.phase = 'morning';
    state.arrivalMinutes = NaN;
    state.completed = false(size(config.rules));
    state.day = 1;
    state.currentLocation = 'apartment';
    state.timeMinutes = double(startMinutes);
    state.activityLog = struct('activityId', {}, 'option', {}, 'location', {}, ...
        'startMinutes', {}, 'endMinutes', {}, 'durationMinutes', {}, ...
        'engineeringStatus', {}, 'energyKWh', {}, 'waterLitres', {}, 'carbonKgCO2e', {}, 'choice', {}, ...
        'lifecycleWaterL', {}, 'foodCarbonKgCO2e', {}, 'electricityCarbonKgCO2e', {}, ...
        'transportCarbonKgCO2e', {});
end
