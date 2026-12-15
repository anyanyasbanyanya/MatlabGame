function activity = ecomaxx_resolve_activity(config, id)
    % Negative IDs are reserved for activities outside the interaction map.
    activity = [];
    if id < 0
        catalogue = struct2cell(config.activities);
        for k = 1:numel(catalogue)
            if catalogue{k}.id == id
                activity = catalogue{k};
                return
            end
        end
    else
        ids = ecomaxx_ids();
        if id > 0 && ismember(id, cell2mat(struct2cell(ids.interaction)))
            activity = ecomaxx_activity(id);
        end
    end
end
