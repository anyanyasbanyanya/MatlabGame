function state = ecomaxx_test_route(state)
    % Follow the real E-key dispatchers using deterministic dialog selections.
    view = 'apartment';
    queue = [];
    ids = ecomaxx_ids();
    i = ids.interaction;
    use(i.shower,1);
    use(i.stove,[1 1]);        % Cook on stove, scrambled eggs and bread
    use(i.entrance,[]);
    use(i.crossing,[]);         % Walk
    assert(state.arrivalMinutes == 470);
    use([],[1 1]);             % Class, no laptop
    use([],2);                 % Enter cafeteria
    use(i.lunch,3);             % Lunch, tomato pasta
    use(i.exit,[]);
    use([],[3 1]);             % Walk home
    use(i.apartment,[]);
    use(i.stove,[2 1]);        % Prepare without heat, sandwich
    assert(state.timeMinutes == 585 && all(state.completed));

    function use(id,choices)
        queue = choices;
        [state,view,finish,message] = ecomaxx_map_interaction(state,view,id,@pick,@(varargin) 'Travel');
        assert(~finish && isempty(message) && isempty(queue));
    end

    function [value,ok] = pick(varargin)
        value = queue(1);
        queue(1) = [];
        ok = true;
    end

end
