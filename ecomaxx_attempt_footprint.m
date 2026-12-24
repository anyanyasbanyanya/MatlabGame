function daily = ecomaxx_attempt_footprint(log, config)
    events = struct('kind', {}, 'choice', {}, 'location', {}, 'durationMinutes', {});
    for k = 1:numel(log)
        event = ecomaxx_log_event(log(k), config);
        if isempty(event)
            daily = struct('dataComplete', false, 'reason', ...
                sprintf('Row %d has incomplete or inconsistent activity details.', k));
            return
        end
        events(end + 1) = event; %#ok<AGROW>
    end
    try
        daily = eco_daily(events, true);
    catch err
        if ~ismember(err.identifier, {'Ecomaxx:InvalidLocation', ...
                'Ecomaxx:TimerMismatch','Ecomaxx:DuplicateRoutine'})
            rethrow(err);
        end
        daily = struct('dataComplete', false, 'reason', err.message);
    end
end
