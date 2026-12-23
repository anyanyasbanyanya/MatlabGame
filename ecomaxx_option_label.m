function label = ecomaxx_option_label(option, minutes)
    label = option;
    if ~strcmp(option, sprintf('%d minutes', minutes))
        label = sprintf('%s (%d min)', option, minutes);
    end
end
