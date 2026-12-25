function lines = ecomaxx_footprint_lines(guide)
    if ~all(isfinite(guide.values))
        lines = {['Daily footprint: ' guide.text{1}]};
        return
    end
    lines = cell(1,4);
    for k = 1:4
        lines{k} = sprintf('%s: %.6g', guide.labels{k}, guide.values(k));
    end
end
