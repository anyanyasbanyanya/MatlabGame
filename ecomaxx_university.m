function result = ecomaxx_university(state)
    % Presentation only. Closing the menu leaves E available to reopen it.
    result = [];
    a = state.config.activities;
    [index, ok] = listdlg('Name', 'University', ...
        'PromptString', 'Choose an activity', 'SelectionMode', 'single', ...
        'ListString', {'Attend class', 'Have lunch', ...
                       'Return to the apartment'}, 'ListSize', [310 100]);
    if ok
        actions = {a.class, a.lunch, a.inbound};
        result = ecomaxx_choose_activity(actions{index});
    end
end
