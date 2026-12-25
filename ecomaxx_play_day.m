function state = ecomaxx_play_day(state)
    % Play one fresh attempt. The caller owns campaign state and navigation.

    [locations, spawns] = ecomaxx_locations();
    activeMap = locations.(state.currentLocation);
    [mapHeight, mapWidth] = size(activeMap.floorMap);

    playerState = spawns.(state.currentLocation);
    playerState.speed = 1;

    gameWindow = figure('Name', 'Ecomaxx - Campaign day', 'NumberTitle', 'off', ...
        'MenuBar', 'none', 'ToolBar', 'none', 'Visible', 'off');
    closeWindow = onCleanup(@() deleteGameWindow(gameWindow));

    mainAx = axes(Parent=gameWindow);
    hold(mainAx, 'on');
    disableDefaultInteractivity(mainAx);

    axis(mainAx, "equal");
    axis(mainAx, [0 mapWidth 0 mapHeight]);
    mainAx.YDir = "reverse";

    overlays = ecomaxx_render_map(mainAx, activeMap);

    player = rectangle(mainAx, ...
        Position = playerPosition(), ...
        FaceColor=[0.85 0.33 0.1], ...
        EdgeColor='black');

    if ~isempty(overlays.foreground)
        children = mainAx.Children;
        mainAx.Children = [overlays.foreground; children(children ~= overlays.foreground)];
    end

    hud = title(mainAx, hudLabel(), 'Interpreter', 'none');

    % Cover the existing axes on campus so layers and player survive the trip.
    campus = uicontrol(gameWindow, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0 0.1 1 0.9], 'Visible', 'off', 'FontSize', 13);
    uicontrol(gameWindow, 'Style', 'pushbutton', 'Units', 'normalized', ...
        'Position', [0.02 0.015 0.23 0.065], 'String', 'Campaign menu', ...
        'Callback', @(~, ~) dispatch(gameWindow, 'escape'));
    uicontrol(gameWindow, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0.26 0.015 0.73 0.055], ...
        'String', 'E - Interact    L - Log    T - Responsibilities    P - Footprint');
    gameWindow.WindowKeyPressFcn = @(window, event) dispatch(window, event.Key);
    gameWindow.CloseRequestFcn = @(window, ~) dispatch(window, 'escape');
    gameWindow.Visible = 'on';
    figure(gameWindow);
    uiwait(gameWindow);
    deleteGameWindow(gameWindow);

    function dispatch(window, key)
        if ~isgraphics(window) || isappdata(window, 'EcomaxxDialogOpen')
            return
        end
        if ismember(key, {'l', 't', 'p', 'e', 'escape'})
            cleanup = onCleanup(@() restoreInput(window));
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
        if ~strcmp(state.currentLocation, 'apartment') || strcmp(state.phase, 'completed')
            return
        end

        modes = {'f1', 'f2', 'f3', 'f4'};
        mode = find(strcmp(key, modes), 1);
        if ~isempty(mode)
            if ~state.config.development, return; end
            visibility = {'off', 'on'};
            overlays.grid.Visible = visibility{1 + (mode == 2)};
            overlays.collision.Visible = visibility{1 + (mode == 3)};
            overlays.interaction.Visible = visibility{1 + (mode == 4)};
            return
        end
        [nextState, moved] = ecomaxx_move_player(playerState, key, activeMap.collisionMap);
        if moved
            playerState = nextState;
            player.Position = playerPosition();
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
        atUniversity = strcmp(state.phase, 'university');
        if atUniversity
            result = ecomaxx_university(state);
        else
            nearby = ecomaxx_nearby_interactions(activeMap.interactionMap, ...
                playerState.row, playerState.col);
            [result, finish] = ecomaxx_interact(nearby, state);
            if finish && isgraphics(gameWindow)
                state = ecomaxx_finish_day(state, finish);
                deleteGameWindow(gameWindow);
                return
            end
        end
        if ~isgraphics(gameWindow) || isempty(result) || ~result.confirmed
            return
        end
        [state, message] = ecomaxx_process_activity(state, result);
        if ~isempty(message)
            uiwait(msgbox(message, 'Activity unavailable', 'modal'));
            return
        end
        hud.String = hudLabel();
        if strcmp(state.phase, 'university')
            arrival = 'On time';
            if state.arrivalMinutes > state.config.deadline
                arrival = 'Late';
            end
            campus.String = {'', 'University', hudLabel(), ...
                sprintf('Arrival %s (%s)   Deadline %s', ...
                ecomaxx_format_time(state.arrivalMinutes), arrival, ...
                ecomaxx_format_time(state.config.deadline)), ...
                'Press E for the university menu.'};
            campus.Visible = 'on';
        elseif atUniversity
            playerState.row = state.config.returnCell(1);
            playerState.col = state.config.returnCell(2);
            player.Position = playerPosition();
            campus.Visible = 'off';
        end
    end

    function label = hudLabel()
        label = sprintf('Day %d   |   %s   |   %s   |   %s', state.day, ...
            ecomaxx_format_time(state.timeMinutes), state.currentLocation, state.phase);
    end

    function position = playerPosition()
        position = [playerState.col - 1, playerState.row - 1, 1, 1];
    end

end

function deleteGameWindow(window)
    if isgraphics(window)
        delete(window);
    end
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
