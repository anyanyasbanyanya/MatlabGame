function [lines, heading] = ecomaxx_responsibility_lines(state)
    heading = 'Responsibilities';
    lines = {sprintf('Day %d   |   %s   |   %s', state.day, ...
        ecomaxx_format_time(state.timeMinutes), state.phase)};
    if state.config.development
        lines{end+1} = 'Developer placeholders count for testing only.';
    end
    lines{end+1} = sprintf('University deadline: %s', ...
        ecomaxx_format_time(state.config.deadline));
    rules = state.config.rules;
    ruleLines = cell(1, numel(rules));
    for k = 1:numel(rules)
        status = 'Incomplete';
        if state.completed(k)
            status = 'Complete';
        elseif rules(k).requiresOnTime && state.arrivalMinutes > state.config.deadline
            status = 'Failed (late)';
        end
        ruleLines{k} = sprintf('%s: %s', rules(k).label, status);
    end
    lines = [lines, ruleLines];
    if strcmp(state.phase, 'completed')
        heading = 'Day completed';
        answers = {'No', 'Yes'};
        lines{end+1} = ['All mandatory responsibilities satisfied: ' answers{1+all(state.completed)}];
        lines{end+1} = 'Engineering results: In development';
        lines{end+1} = 'Sustainability score: In development';
        lines{end+1} = 'Press L after closing to view activity history.';
    end
end
