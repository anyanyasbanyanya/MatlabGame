function [result, view] = ecomaxx_university(state, picker)
    if nargin < 2, picker = @listdlg; end
    result = [];
    view = 'university';
    a = state.config.activities;
    [index, ok] = picker('Name', 'University', ...
        'PromptString', 'Choose an activity', 'SelectionMode', 'single', ...
        'ListString', {'Attend class', 'Have lunch', 'Return to apartment'}, ...
        'ListSize', [310 100]);
    if ~ok, return; end
    switch index
        case 1
            result = ecomaxx_choose_activity(a.class, picker);
        case 2
            view = 'cafeteria';
        case 3
            result = ecomaxx_choose_activity(a.inbound, picker);
    end
end
