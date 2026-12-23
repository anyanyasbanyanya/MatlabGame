function ecomaxx_show_log(state)
    % The caller holds the same input lock as for activity dialogs.
    heading = sprintf('Day %d - Activity log', state.day);
    entries = state.activityLog;
    if isempty(entries)
        uiwait(msgbox('No activities recorded today.', heading, 'modal'));
        return
    end

    rows = cell(numel(entries), 5);
    for k = 1:numel(entries)
        entry = entries(k);
        activity = ecomaxx_resolve_activity(state.config, entry.activityId);
        name = activity.name;
        if strcmp(entry.engineeringStatus, 'developer placeholder')
            name = sprintf('[DEV] %s', activity.name);
        end
        rows(k, :) = {name, entry.option, ...
            ecomaxx_format_time(entry.startMinutes), ...
            ecomaxx_format_time(entry.endMinutes), entry.durationMinutes};
    end

    viewer = dialog('Name', heading, 'Position', [0 0 610 300]);
    movegui(viewer, 'center');
    uitable('Parent', viewer, 'Position', [10 50 590 240], ...
        'Data', rows, 'RowName', [], 'ColumnEditable', false(1, 5), ...
        'ColumnName', {'Activity', 'Option', 'Start', 'End', 'Duration (min)'}, ...
        'ColumnWidth', {175 145 65 65 110});
    uicontrol(viewer, 'Style', 'text', 'Position', [10 10 330 22], ...
        'HorizontalAlignment', 'left', 'String', 'Shower impacts appear after confirmation.');
    uicontrol(viewer, 'Style', 'pushbutton', 'Position', [510 10 90 30], ...
        'String', 'Close', 'Callback', @(~, ~) delete(viewer));
    uiwait(viewer);
end
