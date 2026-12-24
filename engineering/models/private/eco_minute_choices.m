function minutes = eco_minute_choices(kind)
    % Menu order also defines the allowed minute choices for direct calls.
    switch kind
        case 'shower'
            minutes = [5 10 20];
        case 'microwave'
            minutes = [1 3 5];
        case {'tv', 'computer'}
            minutes = [30 60 120];
        case 'stove'
            minutes = [5 10 15 25 30];
        case 'oven'
            minutes = [15 30 45 60];
        case 'class'
            minutes = [0 30 60]; % Laptop use within the fixed class period.
        case 'sink'
            minutes = [1 2 3];
        otherwise
            error('Ecomaxx:UnknownAction', 'No minute choices for this action.');
    end
end
