function [result, finish] = ecomaxx_interact(nearby, state)
    % Dispatch only detected objects. No selection means no activity.
    result = [];
    finish = false;
    if isempty(nearby)
        return
    end
    activities = arrayfun(@ecomaxx_activity, nearby);
    index = 1;
    if numel(activities) > 1
        [index, ok] = listdlg('Name', 'Nearby objects', ...
            'PromptString', 'Choose an object', 'SelectionMode', 'single', ...
            'ListString', {activities.name});
        if ~ok
            return
        end
    end

    activity = activities(index);
    ids = ecomaxx_ids();
    i = ids.interaction;
    a = state.config.activities;
    switch activity.id
        case i.bed
            prompt = 'End the day now?';
            if ~all(state.completed)
                prompt = sprintf('End the day with %d incomplete responsibilities?', ...
                    sum(~state.completed));
            end
            answer = questdlg(prompt, 'Bed', 'End day', 'Cancel', 'Cancel');
            finish = strcmp(answer, 'End day');
            return
        case i.entrance
            if strcmp(state.phase, 'evening')
                uiwait(msgbox('Already home for the evening.', activity.name, 'modal'));
                return
            end
            if state.config.development
                activity = a.outbound;
            end
        case i.fridge
            if state.config.development
                if strcmp(state.phase, 'morning')
                    activity = a.breakfast;
                else
                    activity = a.dinner;
                end
            end
    end
    if isempty(activity.options)
        uiwait(msgbox('In development', activity.name, 'modal'));
        result = ecomaxx_activity_result(activity, []);
    else
        result = ecomaxx_choose_activity(activity);
    end
end
