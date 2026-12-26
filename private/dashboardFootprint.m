function dashboardFootprint(footprint,view,heading)
    white = [.96 .97 1];
    muted = [.76 .81 .87];
    amber = [1 .77 .33];
    dashboardLabel(footprint,[16 241 386 27],heading,18,white,'left','bold');
    names = {'Electricity','Direct water','Lifecycle water','Total carbon'};
    units = {'kWh','L','L','kg CO2e'};
    colors = [amber; .34 .68 1; .24 .83 .78; .76 .60 1];
    for k = 1:4
        y = 181 - (k-1)*58;
        actual = 'Unavailable';
        if isfinite(view.fractions(k))
            actual = sprintf('%.2f %s',view.values(k),units{k});
        end
        dashboardLabel(footprint,[16 y+32 180 21],names{k},15,white,'left','bold');
        dashboardLabel(footprint,[196 y+32 206 21],actual,15,white,'right','bold');
        barStrip(footprint,[16 y+22 386 7],view.fractions(k),colors(k,:));
        typical = sprintf('Typical: %.2f %s',view.typical(k),units{k});
        dashboardLabel(footprint,[16 y 224 19],typical,13,muted,'left','normal');
        if view.above(k)
            dashboardLabel(footprint,[244 y 158 19],'Above typical',13,amber,'right','bold');
        end
    end
end
