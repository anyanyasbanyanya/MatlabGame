function position = ecomaxx_player_position(player, view)
    % Only the drawing grows. Movement and interactions use the center cell.
    switch view
        case 'street'
            side = 3;
        case 'cafeteria'
            side = 2;
        otherwise
            side = 1;
    end
    offset = (side + 1) / 2;
    position = [player.col - offset, player.row - offset, side, side];
end
