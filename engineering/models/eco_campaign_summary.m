function R=eco_campaign_summary(attempts)
% Each finished attempt: .result from eco_daily, .evaluation from eco_score.
% Best successful result per day; first wins ties. Engine owns unlock/history.
if ~isstruct(attempts), error('Ecomaxx:InvalidInput','Supply attempt struct array.'); end
R.bestScores=nan(1,7); R.bestAttemptIndex=zeros(1,7); R.stars=false(1,7);
for i=1:numel(attempts)
    if ~all(isfield(attempts(i),{'result','evaluation'}))
        error('Ecomaxx:MissingData','Attempt requires result and evaluation.');
    end
    s=attempts(i).evaluation;
    if ~all(isfield(s,{'day','passed','score','star'})), error('Ecomaxx:MissingData','Invalid evaluation.'); end
    if ~isequal(s.passed,true), continue; end
    d=s.day; eco_check(d,'day',true);
    if ~ismember(d,1:7) || ~isfinite(s.score) || s.score<0 || s.score>100+1e-9 ...
            || ~isequal(attempts(i).result.dataComplete,true)
        error('Ecomaxx:InvalidInput','Invalid successful attempt.');
    end
    if isnan(R.bestScores(d)) || s.score>R.bestScores(d)
        R.bestScores(d)=s.score; R.bestAttemptIndex(d)=i;
    end
    R.stars(d)=R.stars(d)||isequal(s.star,true);
end
R.completed=all(R.bestAttemptIndex>0); R.starCount=sum(R.stars);
R.score=NaN; R.rank='Unavailable'; R.weeklyTotals=[];
if R.completed
    R.score=mean(R.bestScores); R.rank=eco_rank(R.score);
    R.weeklyTotals=eco_period([attempts(R.bestAttemptIndex).result]);
end
end
