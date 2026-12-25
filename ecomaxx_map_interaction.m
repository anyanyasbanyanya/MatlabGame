function [state, view, finish, message] = ecomaxx_map_interaction(state, view, nearby, picker, confirm)
    % The street is a view of the home side of the commute.
    if nargin < 4, picker = @listdlg; end
    if nargin < 5, confirm = @questdlg; end
    finish = false;
    message = '';
    if strcmp(state.phase, 'completed') || (isempty(nearby) && ~strcmp(view, 'university'))
        return
    end
    ids = ecomaxx_ids();
    i = ids.interaction;
    a = state.config.activities;
    switch view
        case 'apartment'
            if ismember(i.entrance, nearby)
                if strcmp(state.phase, 'morning')
                    view = 'street';
                else
                    message = 'Already home for the evening.';
                end
                return
            end
            [result, finish] = ecomaxx_interact(nearby, state, picker, confirm);
        case 'street'
            if ismember(i.apartment, nearby)
                view = 'apartment';
                return
            end
            if ~strcmp(state.phase, 'morning')
                message = 'Already home for the evening.';
                return
            end
            % Engineering transport choices: car, bus, walking.
            mode = find(ismember([i.taxi i.bus i.crossing], nearby), 1);
            if isempty(mode), return; end
            option = find(a.outbound.choices == mode, 1);
            label = ecomaxx_option_label(a.outbound.options{option}, a.outbound.minutes(option));
            answer = confirm(['Travel to university? ' label], 'To university', ...
                'Travel', 'Cancel', 'Cancel');
            if ~strcmp(answer, 'Travel'), return; end
            result = ecomaxx_activity_result(a.outbound, option);
        case 'university'
            [result, view] = ecomaxx_university(state, picker);
        case 'cafeteria'
            if ismember(i.exit, nearby)
                view = 'university';
                return
            end
            if ~ismember(i.lunch, nearby), return; end
            result = ecomaxx_choose_activity(a.lunch, picker);
    end
    if isempty(result) || ~result.confirmed, return; end
    [state, message] = ecomaxx_process_activity(state, result);
    if isempty(message)
        if result.activityId == a.outbound.id
            view = 'university';
        elseif result.activityId == a.inbound.id
            view = 'street';
        end
    end
end
