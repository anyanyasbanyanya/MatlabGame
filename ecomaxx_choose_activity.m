function result = ecomaxx_choose_activity(activity, picker)
    if nargin < 2
        picker = @listdlg;
    end
    labels = cell(size(activity.options));
    for k = 1:numel(labels)
        labels{k} = ecomaxx_option_label(activity.options{k}, activity.minutes(k));
    end
    prompt = 'Choose an option';
    if activity.id < 0 && ~isfield(activity, 'kind')
        prompt = 'Developer placeholder - choose an option';
    end
    [choice, ok] = picker('Name', activity.name, ...
        'PromptString', prompt, 'SelectionMode', 'single', ...
        'ListString', labels, 'ListSize', [310 130]);
    if ~ok
        choice = [];
    end
    result = ecomaxx_activity_result(activity, choice);
end
