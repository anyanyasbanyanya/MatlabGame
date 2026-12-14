function result = ecomaxx_choose_activity(activity)
    labels = cell(size(activity.options));
    for k = 1:numel(labels)
        labels{k} = sprintf('%s (%d min)', activity.options{k}, activity.minutes(k));
    end
    prompt = 'Choose a duration';
    if activity.id < 0
        prompt = 'Developer placeholder - choose an option';
    end
    [choice, ok] = listdlg('Name', activity.name, ...
        'PromptString', prompt, 'SelectionMode', 'single', ...
        'ListString', labels, 'ListSize', [310 90]);
    if ~ok
        choice = [];
    end
    result = ecomaxx_activity_result(activity, choice);
end
