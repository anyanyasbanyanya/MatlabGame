function state = ecomaxx_play_day(state)
    % Play one fresh attempt. The caller owns campaign state and navigation.

    [locations, spawns] = ecomaxx_locations();
    view = state.currentLocation;
    activeMap = locations.(view);
    playerState = [];
    overlays = [];
    player = [];
    hud = [];

    gameWindow = figure('Name', 'Ecomaxx - Campaign day', 'NumberTitle', 'off', ...
        'MenuBar', 'none', 'ToolBar', 'none', 'Visible', 'off');
    closeWindow = onCleanup(@() deleteGameWindow(gameWindow));

    mainAx = axes('Parent', gameWindow);
    hold(mainAx, 'on');
    if ~exist('OCTAVE_VERSION','builtin')
        disableDefaultInteractivity(mainAx);
    end

    loadMap('');
    uicontrol(gameWindow, 'Style', 'pushbutton', 'Units', 'normalized', ...
        'Position', [0.02 0.015 0.23 0.065], 'String', 'Campaign menu', ...
        'Callback', @(~, ~) dispatch(gameWindow, 'escape'));
    uicontrol(gameWindow, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0.26 0.015 0.73 0.055], ...
        'String', 'E - Interact    L - Log    T - Responsibilities    P - Footprint');
    keyCallback = 'WindowKeyPressFcn';
    if exist('OCTAVE_VERSION','builtin')
        keyCallback = 'KeyPressFcn';
    end
    set(gameWindow,keyCallback,@(window, event) dispatch(window, event.Key));
    set(gameWindow,'CloseRequestFcn',@(window, ~) dispatch(window, 'escape'));
    set(gameWindow,'Visible','on');
    figure(gameWindow);
    uiwait(gameWindow);
    deleteGameWindow(gameWindow);

    function dispatch(window, key)
        if ~isgraphics(window) || isappdata(window, 'EcomaxxDialogOpen')
            return
        end
        if ismember(key, {'l', 't', 'p', 'e', 'escape'})
            cleanup = inputCleanup(window);
            setappdata(window, 'EcomaxxDialogOpen', true);
            switch key
                case 'escape'
                    leaveDay();
                case 'l'
                    ecomaxx_show_log(state);
                case 'p'
                    uiwait(msgbox(ecomaxx_live_footprint(state), ...
                        'Current environmental footprint', 'modal'));
                case 't'
                    showResponsibilities();
                case 'e'
                    if ~strcmp(state.phase, 'completed')
                        interact();
                    end
            end
            return
        end
        if strcmp(state.phase, 'completed') || isempty(playerState)
            return
        end

        modes = {'f1', 'f2', 'f3', 'f4'};
        mode = find(strcmp(key, modes), 1);
        if ~isempty(mode)
            if ~state.config.development, return; end
            visibility = {'off', 'on'};
            set(overlays.grid,'Visible',visibility{1 + (mode == 2)});
            set(overlays.collision,'Visible',visibility{1 + (mode == 3)});
            set(overlays.interaction,'Visible',visibility{1 + (mode == 4)});

            if exist('OCTAVE_VERSION','builtin')
                drawnow('expose');
            end

            return
        end
        if ismember(key, {'up','down','left','right'})
            key = [key 'arrow']; % Octave omits MATLAB's arrow suffix.
        end
        [nextState, moved] = ecomaxx_move_player(playerState, key, activeMap.collisionMap);
        if moved
            playerState = nextState;
            positionPlayer();

            if exist('OCTAVE_VERSION','builtin')
                drawnow('expose');
            end
        end
    end

    function leaveDay()
        if ~strcmp(state.phase, 'completed')
            choice = questdlg('Abandon this attempt and return to the campaign menu?', ...
                'Leave day', 'Abandon day', 'Continue playing', 'Continue playing');
            if ~strcmp(choice, 'Abandon day')
                return
            end
        end
        deleteGameWindow(gameWindow);
    end

    function showResponsibilities()
        [lines, heading] = ecomaxx_responsibility_lines(state);
        uiwait(msgbox(lines, heading, 'modal'));
    end

    function interact()
        nearby = [];
        if ~isempty(playerState)
            nearby = ecomaxx_nearby_interactions(activeMap.interactionMap, ...
                playerState.row, playerState.col);
        end
        previous = view;
        [state, view, finish, message] = ecomaxx_map_interaction(state, view, nearby);
        if ~isgraphics(gameWindow), return; end
        if finish
            state = ecomaxx_finish_day(state, finish);
            deleteGameWindow(gameWindow);
        elseif ~isempty(message)
            uiwait(msgbox(message, 'Activity unavailable', 'modal'));
        elseif ~strcmp(previous, view)
            loadMap(previous);
        else
            set(hud,'String',hudLabel());
        end
    end

    function loadMap(previousView)
        activeMap = locations.(view);
        cla(mainAx);
        overlays = ecomaxx_render_map(mainAx, activeMap);
        if strcmp(view, 'university')
            playerState = [];
            player = [];
            hud = title(mainAx, hudLabel(), 'Interpreter', 'none');
            return
        end
        playerState = spawns.(view);
        playerState.speed = 1;
        if strcmp(view, 'apartment') && strcmp(previousView, 'street')
            playerState.row = state.config.returnCell(1);
            playerState.col = state.config.returnCell(2);
        elseif strcmp(view, 'street') && strcmp(state.phase, 'evening')
            playerState.row = activeMap.returnCell(1);
            playerState.col = activeMap.returnCell(2);
        end
        if exist('OCTAVE_VERSION','builtin')
            % Qt draws coplanar patch fills behind the image.
            player = patch(mainAx,[0 1 1 0],[0 0 1 1],[2 2 2 2],[.85 .33 .1]);
            positionPlayer();
        else
            player = rectangle(mainAx, 'Position', ecomaxx_player_position(playerState, view), ...
                'FaceColor', [0.85 0.33 0.1], 'EdgeColor', 'black');
        end
        if ~isempty(overlays.foreground)
            children = get(mainAx,'Children');
            set(mainAx,'Children',[overlays.foreground(:); children(~ismember(children,overlays.foreground))]);
        end
        hud = title(mainAx, hudLabel(), 'Interpreter', 'none');
    end

    function positionPlayer()
        pos = ecomaxx_player_position(playerState, view);
        if exist('OCTAVE_VERSION','builtin')
            set(player,'XData',pos(1)+pos(3)*[0;1;1;0],'YData',pos(2)+pos(4)*[0;0;1;1]);
        else
            set(player,'Position',pos);
        end
    end

    function label = hudLabel()
        label = sprintf('Day %d   |   %s   |   %s   |   %s', state.day, ...
            ecomaxx_format_time(state.timeMinutes), activeMap.name, state.phase);
        if strcmp(view, 'university')
            arrival = 'On time';
            if state.arrivalMinutes > state.config.deadline, arrival = 'Late'; end
            label = {label, sprintf('Arrival %s (%s)   Deadline %s   |   E - Menu', ...
                ecomaxx_format_time(state.arrivalMinutes), arrival, ...
                ecomaxx_format_time(state.config.deadline))};
        end
    end


end

function deleteGameWindow(window)
    if isgraphics(window)
        delete(window);
    end
end

function cleanup = inputCleanup(window)
    % Keep Octave's cleanup callback outside the nested dispatch workspace.
    cleanup = onCleanup(@() restoreInput(window));
end

function restoreInput(window)
    if isgraphics(window)
        % Drain queued keys while locked, even if the dialog raised an error.
        unlock = onCleanup(@() releaseDialogLock(window));
        figure(window);
        drawnow
    end
end

function releaseDialogLock(window)
    if isgraphics(window) && isappdata(window, 'EcomaxxDialogOpen')
        rmappdata(window, 'EcomaxxDialogOpen');
    end
end
