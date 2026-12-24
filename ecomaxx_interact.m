function [result, finish] = ecomaxx_interact(nearby, state, picker)
    % Dispatch only detected objects. No selection means no activity.
    if nargin < 3
        picker = @listdlg;
    end
    result = [];
    finish = false;
    if isempty(nearby)
        return
    end
    activities = arrayfun(@ecomaxx_activity, nearby);
    index = 1;
    if numel(activities) > 1
        [index, ok] = picker('Name', 'Nearby objects', ...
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
            return
        case {i.stove, i.oven}
            recipes = eco_meals();
            if activity.id == i.oven
                group = [recipes.ovenMinutes] > 0;
            else
                [action, ok] = picker('Name', activity.name, ...
                    'PromptString', 'Choose a kitchen activity', 'SelectionMode', 'single', ...
                    'ListString', {'Cook on stove', 'Prepare without heat', 'Make tea or coffee'});
                if ~ok
                    return
                end
                if action == 3
                    result = ecomaxx_choose_activity(ecomaxx_activity(i.kettle), picker);
                    return
                elseif action == 1
                    group = [recipes.stoveMinutes] > 0;
                else
                    group = [recipes.stoveMinutes] == 0 & [recipes.ovenMinutes] == 0;
                end
            end
            if strcmp(state.phase, a.breakfast.phase)
                activity = a.breakfast;
            else
                activity = a.dinner;
            end
            keep = ismember(activity.choices, [recipes(group).id]);
            activity.options = activity.options(keep);
            activity.minutes = activity.minutes(keep);
            activity.choices = activity.choices(keep);
    end
    if isempty(activity.options)
        uiwait(msgbox('In development', activity.name, 'modal'));
        result = ecomaxx_activity_result(activity, []);
    else
        result = ecomaxx_choose_activity(activity, picker);
    end
end
