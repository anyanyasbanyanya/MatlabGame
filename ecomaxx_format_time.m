function label = ecomaxx_format_time(timeMinutes)
    % Keep extended hours (24:00, 24:01, ...) until day progression exists.
    label = sprintf('%02d:%02d', floor(timeMinutes / 60), mod(timeMinutes, 60));
end
