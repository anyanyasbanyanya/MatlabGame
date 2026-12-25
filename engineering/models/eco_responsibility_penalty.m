function penalty = eco_responsibility_penalty(missingCount, C)
    penalty = min(1, C.penaltyPerMissingResponsibility * double(missingCount));
end
