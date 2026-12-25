function lines = ecomaxx_live_footprint(state)
    snapshot.day = state.day;
    snapshot.activityLog = state.activityLog;
    snapshot.footprint = ecomaxx_attempt_footprint(state.activityLog, state.config);
    guide = ecomaxx_daily_guide(snapshot);
    heading = sprintf('Day %d  |  %s', state.day, ecomaxx_format_time(state.timeMinutes));
    lines = [{heading, ''}, ecomaxx_footprint_lines(guide), {'', ...
        'Estimates include recorded activities and full-day passive consumption.'}];
end
