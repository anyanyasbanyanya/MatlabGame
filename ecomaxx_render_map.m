function overlays = ecomaxx_render_map(ax, map)
    asset = fullfile(fileparts(mfilename('fullpath')), 'assets', 'maps', map.artwork);
    if ~isfield(map, 'floorMap')
        rgb = imread(asset);
        image(ax, 'CData', rgb);
        axis(ax, [0.5 size(rgb,2)+0.5 0.5 size(rgb,1)+0.5]);
        set(ax,'YDir','reverse','DataAspectRatio',[1 1 1]);
        overlays = [];
        return
    end
    [height, width] = size(map.floorMap);
    axis(ax, [0 width 0 height]);
    set(ax,'YDir','reverse','DataAspectRatio',[1 1 1]);
    overlays.foreground = [];
    if isfile(asset)
        [rgb, ~, alpha] = imread(asset);
        % Image XData/YData locate pixel centers, not outside edges.
        dx = width / size(rgb, 2);
        dy = height / size(rgb, 1);
        set(ax,'DataAspectRatio',[dx/dy 1 1]);
        background = image(ax, 'XData', [dx/2, width-dx/2], ...
            'YData', [dy/2, height-dy/2], 'CData', rgb);
        octave = exist('OCTAVE_VERSION','builtin');
        if octave && ~isempty(alpha)
            % Qt ignores image AlphaData. Composite against the black map background.
            rgb = uint8(double(rgb) .* (double(alpha) / double(intmax(class(alpha)))));
            set(background,'CData',rgb);
        end
        if strcmp(map.artwork, 'apartmentPXL.png')
            % The sofa crest projects up to 15 pixels into the otherwise clear
            % lane above it. Keep those painted pixels visible over the player.
            if octave
                for k = 1:2
                    if k == 1
                        rows = 826:835; cols = 1136:1175;
                    else
                        rows = 836:840; cols = 1131:1185;
                    end
                    overlays.foreground(k) = image(ax,'XData',(cols([1 end])-.5)*dx, ...
                        'YData',(rows([1 end])-.5)*dy,'CData',rgb(rows,cols,:));
                end
            else
                crest = false(size(rgb, 1), size(rgb, 2));
                crest(826:835, 1136:1175) = true;
                crest(836:840, 1131:1185) = true;
                overlays.foreground = image(ax, 'XData', get(background,'XData'), ...
                    'YData', get(background,'YData'), 'CData', rgb, 'AlphaData', double(crest));
            end
        end
        if ~octave && ~isempty(alpha)
            set(background,'AlphaData',double(alpha) / double(intmax(class(alpha))));
        end
    else
        drawFallback(ax, map);
    end
    set(ax,'Color',[0 0 0]);

    ids = ecomaxx_ids();
    i = ids.interaction;
    points = [i.apartment i.taxi i.bus i.crossing i.lunch i.exit];
    names = {'Home', 'Taxi', 'Bus', 'Walk', 'Lunch', 'Exit to university'};
    for k = 1:numel(points)
        [rows, cols] = find(map.interactionMap == points(k));
        if isempty(rows), continue; end
        y = min(rows) - 2;
        if points(k) == i.crossing, y = 31; end
        if points(k) == i.exit
            y = max(rows) + 2;
        end
        x = mean(cols)-0.5;
        if points(k) == i.crossing, x = 112; end
        text(ax, x, y, names{k}, 'HorizontalAlignment', 'center', ...
            'FontSize', 8, 'Color', 'white', 'BackgroundColor', [0.1 0.1 0.12], 'Margin', 1);
    end

    % Create overlays once, before the player, and toggle their visibility.
    cols = 0:width;
    rows = 0:height;
    x = [cols; cols; nan(size(cols))];
    y = [zeros(size(cols)); height*ones(size(cols)); nan(size(cols))];
    u = [zeros(size(rows)); width*ones(size(rows)); nan(size(rows))];
    v = [rows; rows; nan(size(rows))];
    overlays.grid = line(ax, [x(:); u(:)], [y(:); v(:)], ...
        'Color', [0.65 0.65 0.65], 'LineWidth', 0.5, 'Visible', 'off');
    overlays.collision = maskImage(ax, map.collisionMap, [240 65 65]);
    overlays.interaction = maskImage(ax, map.interactionMap ~= 0, [25 225 210]);
end

function h = maskImage(ax, mask, color)
    [height, width] = size(mask);
    if exist('OCTAVE_VERSION','builtin')
        [r,c] = find(mask);
        h = patch(ax,c.' + [-1;0;0;-1],r.' + [-1;-1;0;0],color/255, ...
            'EdgeColor','none','FaceAlpha',0.4,'Visible','off');
        set(h,'ZData',ones(size(get(h,'XData'))));
        return
    end
    rgb = repmat(reshape(uint8(color), 1, 1, 3), height, width);
    h = image(ax, 'XData', [0.5 width-0.5], 'YData', [0.5 height-0.5], ...
        'CData', rgb, 'AlphaData', 0.4 * double(mask), 'Visible', 'off');
end

function drawFallback(ax, map)
    % RGB rows correspond to the permanent layer IDs in ecomaxx_ids, plus one.
    floors = uint8([37 46 50;       % outside
                    201 168 127;    % wood
                    178 207 205;    % tile
                    117 151 129;    % carpet
                    229 193 113]);  % threshold
    objects = uint8([0 0 0;         % transparent
                     70 78 86;      % wall
                     117 144 190;   % bed
                     60 122 112;     % sofa
                     144 96 64;     % table
                     211 222 230;   % fridge
                     95 100 112;    % stove
                     104 171 197;   % sink
                     133 193 213;   % shower
                     139 155 180;   % washer
                     44 53 70;      % TV
                     243 205 105;    % lamp
                     116 85 72;     % computer desk
                     215 210 197;   % toilet
                     164 151 157;   % microwave
                     92 82 88;      % oven
                     211 179 114;   % entrance
                     158 99 86;     % chair
                     160 153 146;   % counter
                     239 174 44;    % vehicle
                     68 92 134;     % shelter
                     85 92 74]);    % obstacle
    [height, width] = size(map.floorMap);
    x = [0.5, width - 0.5];
    y = [0.5, height - 0.5];
    image(ax, 'XData', x, 'YData', y, 'CData', tileColors(map.floorMap, floors));
    image(ax, 'XData', x, 'YData', y, 'CData', tileColors(map.objectMap, objects), ...
          'AlphaData', map.objectMap ~= 0);
end

function rgb = tileColors(layer, palette)
    [height, width] = size(layer);
    rgb = reshape(palette(double(layer(:)) + 1, :), height, width, 3);
end
