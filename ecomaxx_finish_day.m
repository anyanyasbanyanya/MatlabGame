function state = ecomaxx_finish_day(state, confirmed)
    % The bed freezes the clock and log, even for an incomplete day.
    if confirmed && ismember(state.phase, {'morning', 'evening'})
        state.phase = 'completed';
    end
end
