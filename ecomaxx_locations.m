function [locations, spawns] = ecomaxx_locations()
    [locations.apartment, spawns.apartment] = ecomaxx_apartment();
    [locations.street, spawns.street] = ecomaxx_street();
    [locations.university, spawns.university] = ecomaxx_cafeteria();
end
