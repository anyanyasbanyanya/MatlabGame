function [campaign,attempt] = ecomaxx_finish_profile(campaign,day,events)
    [campaign,state] = ecomaxx_campaign_state('start',campaign,day);
    ids = ecomaxx_ids();
    fixtures = {'shower','kettle','toilet','sink','kitchenSink','tv','computer','microwave','washer'};
    activities = struct2cell(state.config.activities);
    for k = 1:numel(fixtures)
        activities{end+1} = ecomaxx_activity(ids.interaction.(fixtures{k}));
    end
    kinds = cellfun(@(a) a.kind,activities,'UniformOutput',false);
    for event = events
        activity = activities{strcmp(kinds,event.kind)};
        index = find(all(activity.choices == event.choice.',1));
        [state,message] = ecomaxx_process_activity(state,ecomaxx_activity_result(activity,index));
        assert(isempty(message));
    end
    [campaign,attempt] = ecomaxx_campaign_state('finish',campaign,ecomaxx_finish_day(state,true));
end
