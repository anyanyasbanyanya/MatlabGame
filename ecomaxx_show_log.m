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
        [~, activity] = ecomaxx_log_event(entry, state.config);
        name = 'Recorded activity';
        if ~isempty(activity), name = activity.name; end
        if isfield(entry,'engineeringStatus') && strcmp(entry.engineeringStatus, 'developer placeholder')
            name = sprintf('[DEV] %s', name);
        end
        rows(k,:) = {name, 'Unavailable', 'Unavailable', 'Unavailable', 'Unavailable'};
        if isfield(entry,'option'), rows{k,2} = entry.option; end
        if isfield(entry,'startMinutes'), rows{k,3} = ecomaxx_format_time(entry.startMinutes); end
        if isfield(entry,'endMinutes'), rows{k,4} = ecomaxx_format_time(entry.endMinutes); end
        if isfield(entry,'durationMinutes'), rows{k,5} = entry.durationMinutes; end
    end

    viewer = dialog('Name', heading, 'Position', [0 0 680 390]);
    movegui(viewer, 'center');
    uitable('Parent', viewer, 'Position', [10 130 660 250], ...
        'Data', rows, 'RowName', [], 'ColumnEditable', false(1, 5), ...
        'ColumnName', {'Activity', 'Option', 'Start', 'End', 'Duration (min)'}, ...
        'ColumnWidth', {145 245 65 65 105}, 'CellSelectionCallback', @selectRow);
    detail = uicontrol(viewer, 'Style', 'text', 'Position', [15 10 425 110], ...
        'HorizontalAlignment', 'left');
    selected = numel(entries);
    showDetail(selected);
    uicontrol(viewer, 'Style', 'pushbutton', 'Position', [452 50 218 30], ...
        'String', 'What do these numbers mean?', 'Callback', @openGuide);
    uicontrol(viewer, 'Style', 'pushbutton', 'Position', [580 10 90 30], ...
        'String', 'Close', 'Callback', @(~, ~) delete(viewer));
    uiwait(viewer);

    function selectRow(~, event)
        if ~isempty(event.Indices)
            showDetail(event.Indices(1, 1));
        end
    end

    function openGuide(~, ~)
        ecomaxx_show_guide(viewer, ecomaxx_row_guide(entries(selected), state.config));
    end

    function showDetail(index)
        selected = index;
        title = sprintf('Row %d: %s - %s', index, rows{index,1}, rows{index,2});
        set(detail, 'String', [{title}, ecomaxx_log_footprint(entries(index))]);
    end
end
