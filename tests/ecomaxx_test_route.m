function state = ecomaxx_test_route(state)
    % Follow the real E-key dispatchers using deterministic dialog selections.
    queue = [];
    ids = ecomaxx_ids();
    i = ids.interaction;
    use(i.shower,1);
    use(i.stove,[1 1]);        % Cook on stove, scrambled eggs and bread
    use(i.entrance,1);         % Walk
    assert(state.arrivalMinutes == 470);
    campus([1 1]);             % Class, no laptop
    campus([2 3]);             % Lunch, tomato pasta
    campus([3 1]);             % Walk home
    use(i.stove,[2 1]);        % Prepare without heat, sandwich
    assert(state.timeMinutes == 585 && all(state.completed));

    function use(id,choices)
        queue = choices;
        result = ecomaxx_interact(id,state,@pick);
        accept(result);
    end

    function campus(choices)
        queue = choices;
        accept(ecomaxx_university(state,@pick));
    end

    function [value,ok] = pick(varargin)
        value = queue(1);
        queue(1) = [];
        ok = true;
    end

    function accept(result)
        [state,message] = ecomaxx_process_activity(state,result);
        assert(isempty(message) && isempty(queue));
    end
end
