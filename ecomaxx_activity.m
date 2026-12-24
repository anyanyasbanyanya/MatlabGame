function activity = ecomaxx_activity(id)
    % One entry per interaction ID. Empty options indicate pending activities.
    ids = ecomaxx_ids();
    i = ids.interaction;
    names{i.fridge} = 'Refrigerator';
    names{i.stove} = 'Stove';
    names{i.sink} = 'Bathroom sink';
    names{i.shower} = 'Shower';
    names{i.washer} = 'Washing machine';
    names{i.tv} = 'Television';
    names{i.lamp} = 'Lamp';
    names{i.bed} = 'Bed';
    names{i.computer} = 'Computer';
    names{i.toilet} = 'Toilet';
    names{i.microwave} = 'Microwave';
    names{i.oven} = 'Oven';
    names{i.entrance} = 'Main entrance';
    names{i.kitchenSink} = 'Wash dishes';

    names{i.kettle} = 'Kettle';

    activity.id = id;
    activity.name = names{id};
    activity.options = {};
    activity.minutes = [];
    kinds = cell(size(names));
    kinds([i.shower i.microwave i.tv i.computer i.sink i.toilet i.kitchenSink i.washer]) = ...
        {'shower', 'microwave', 'tv', 'computer', 'sink', 'toilet', 'dishwashing', 'washer'};
    kinds([i.stove i.oven i.kettle]) = {'stove', 'oven', 'kettle'};
    activity.kind = kinds{id};
    activity.choices = [];
    if ~isempty(activity.kind)
        options = eco_options(activity.kind, 'home');
        activity.options = {options.label};
        activity.minutes = [options.durationMinutes];
        activity.choices = vertcat(options.choice).'; % One choice per column.
    end
end
