function result = ecomaxx_university(state, picker)
    % Presentation only. Closing the menu leaves E available to reopen it.
    if nargin < 2
        picker = @listdlg;
    end
    result = [];
    a = state.config.activities;
    [index, ok] = picker('Name', 'University', ...
        'PromptString', 'Choose an activity', 'SelectionMode', 'single', ...
        'ListString', {'Attend class', 'Have lunch', ...
                       'Return to the apartment'}, 'ListSize', [310 100]);
    if ok
        actions = {a.class, a.lunch, a.inbound};
        result = ecomaxx_choose_activity(actions{index}, picker);
    end
end
