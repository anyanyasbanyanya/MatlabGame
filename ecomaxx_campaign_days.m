function days = ecomaxx_campaign_days()
    % Each day can override its own schedule, rules and activity definitions.
    metadata = {
        'A Sustainable Start', 'Introduction';
        'Every Drop Counts', 'Water conservation';
        'Powering Down', 'Electricity conservation';
        'The Green Commute', 'Transportation emissions';
        'Smart Living', 'Appliance efficiency';
        'Finding Balance', 'Combined objectives';
        'The Final Challenge', 'Overall sustainability'
    };
    template = struct('number', 0, 'name', '', 'theme', '', ...
        'startMinutes', 7 * 60, 'config', ecomaxx_daily_config());
    days = repmat(template, 1, size(metadata, 1));
    for n = 1:numel(days)
        days(n).number = n;
        days(n).name = metadata{n, 1};
        days(n).theme = metadata{n, 2};
    end
end
