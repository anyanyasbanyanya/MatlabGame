function result = ecomaxx_university(state, nearby, picker)
    if nargin < 3, picker = @listdlg; end
    ids = ecomaxx_ids();
    i = ids.interaction;
    a = state.config.activities;
    if ismember(i.class, nearby)
        result = ecomaxx_choose_activity(a.class, picker);
    elseif ismember(i.lunch, nearby)
        result = ecomaxx_choose_activity(a.lunch, picker);
    elseif ismember(i.exit, nearby)
        result = ecomaxx_choose_activity(a.inbound, picker);
    else
        result = [];
    end
end
