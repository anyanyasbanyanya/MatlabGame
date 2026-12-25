function [locations, spawns] = ecomaxx_locations()
    [locations.apartment, spawns.apartment] = ecomaxx_apartment();
    [locations.street, spawns.street] = ecomaxx_street();
    locations.university.name = "University";
    locations.university.artwork = 'universityOverview.png';
    [locations.cafeteria, spawns.cafeteria] = ecomaxx_cafeteria();
end
