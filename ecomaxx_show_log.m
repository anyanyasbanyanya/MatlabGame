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

    viewer = dialog('Name', heading, 'Position', [0 0 680 390]);
    movegui(viewer, 'center');
    uitable('Parent', viewer, 'Position', [10 130 660 250], ...
        'Data', rows, 'RowName', [], 'ColumnEditable', false(1, 5), ...
        'ColumnName', {'Activity', 'Option', 'Start', 'End', 'Duration (min)'}, ...
        'ColumnWidth', {145 245 65 65 105}, 'CellSelectionCallback', @selectRow);
    detail = uicontrol(viewer, 'Style', 'text', 'Position', [15 10 535 110], ...
        'HorizontalAlignment', 'left');
    showDetail(numel(entries));
    uicontrol(viewer, 'Style', 'pushbutton', 'Position', [580 10 90 30], ...
        'String', 'Close', 'Callback', @(~, ~) delete(viewer));
    uiwait(viewer);

    function selectRow(~, event)
        if ~isempty(event.Indices)
            showDetail(event.Indices(1, 1));
        end
    end

    function showDetail(index)
        title = sprintf('Row %d: %s - %s', index, rows{index,1}, entries(index).option);
        set(detail, 'String', [{title}, ecomaxx_log_footprint(entries(index))]);
    end
end
