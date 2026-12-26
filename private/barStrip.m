function barStrip(parent,position,fraction,color)
    uipanel(parent,'Units','pixels','Position',position,'BorderType','none', ...
        'BackgroundColor',[.26 .30 .36]);
    if isfinite(fraction) && fraction > 0
        position(3) = max(1,round(position(3)*fraction));
        uipanel(parent,'Units','pixels','Position',position,'BorderType','none', ...
            'BackgroundColor',color);
    end
end
