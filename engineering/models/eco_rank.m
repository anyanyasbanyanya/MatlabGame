function rank=eco_rank(score)
C=eco_constants();
if ~isnumeric(score) || ~isreal(score) || ~isscalar(score) || ~isfinite(score) || score<0 || score>100+C.tolerance
    rank='Unavailable';
elseif score>=C.rankGold-C.tolerance, rank='Gold';
elseif score>=C.rankSilver-C.tolerance, rank='Silver';
elseif score>=C.minimumScore-C.tolerance, rank='Bronze';
else, rank='Below passing score';
end
end
