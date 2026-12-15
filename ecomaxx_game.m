function ecomaxx_game()

    % Project paths

    projectPath = fileparts(mfilename('fullpath'));
    addpath(fullfile(projectPath, 'locations'));

    % Location Initialization
    
    [locations, spawns] = ecomaxx_locations();
    state = ecomaxx_game_state();
    activeMap = locations.(state.currentLocation);
    % DEBUGGING disp(activeMap);
    [mapHeight, mapWidth] = size(activeMap.floorMap);
    

    playerState = spawns.(state.currentLocation);
    playerState.speed = 1;

    % Graphics 

    gameWindow = figure(Name = "Ecomaxx|Prototype");
    
    mainAx = axes(Parent=gameWindow);
    hold(mainAx, 'on');
    disableDefaultInteractivity(mainAx);
    
    axis(mainAx, "equal");
    axis(mainAx, [0 mapWidth 0 mapHeight]);
    mainAx.YDir = "reverse";
    % axis(mainAx, "off");
    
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
        'Position', [0 0 1 1], 'Visible', 'off', 'FontSize', 13);

    % Player Input 
    gameWindow.KeyPressFcn = @onKeyPress;

    function onKeyPress(window, keyPress)
        if isappdata(window, 'EcomaxxDialogOpen')
            return
        end
        if ismember(keyPress.Key, {'l', 't', 'e'})
            cleanup = onCleanup(@() restoreInput(window));
            setappdata(window, 'EcomaxxDialogOpen', true);
            switch keyPress.Key
                case 'l'
                    ecomaxx_show_log(state);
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
        mode = find(strcmp(keyPress.Key, modes), 1);
        if ~isempty(mode)
            visibility = {'off', 'on'};
            overlays.grid.Visible = visibility{1 + (mode == 2)};
            overlays.collision.Visible = visibility{1 + (mode == 3)};
            overlays.interaction.Visible = visibility{1 + (mode == 4)};
            return
        end
        [nextState, moved] = ecomaxx_move_player(playerState, keyPress.Key, activeMap.collisionMap);
        if moved
            playerState = nextState;
            player.Position = playerPosition();
        end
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
                hud.String = hudLabel();
                showResponsibilities();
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
            campus.String = {'', 'University (developer placeholder)', hudLabel(), ...
                sprintf('Arrival %s (%s)   Deadline %s', ...
                ecomaxx_format_time(state.arrivalMinutes), arrival, ...
                ecomaxx_format_time(state.config.deadline)), ...
                'E - University menu    L - Log    T - Responsibilities'};
            campus.Visible = 'on';
        elseif atUniversity
            playerState.row = state.config.returnCell(1);
            playerState.col = state.config.returnCell(2);
            player.Position = playerPosition();
            campus.Visible = 'off';
        elseif result.activityId > 0
            activity = ecomaxx_activity(result.activityId);
            summary = sprintf('%s (%d min)', result.option, result.durationMinutes);
            uiwait(msgbox({summary, 'Engineering results: In development'}, ...
                activity.name, 'modal'));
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
