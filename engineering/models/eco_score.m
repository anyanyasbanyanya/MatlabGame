function S = eco_score(D, day, responsibilitiesComplete, missingCount)
% Evaluate one attempt; the SE1 engine independently checks actual arrival,
% required sequence, bed confirmation etc. Pass only with complete model data.
C=eco_constants();
eco_check(day,'campaign day',true);
if ~ismember(day,1:7) || ~islogical(responsibilitiesComplete) || ~isscalar(responsibilitiesComplete)
    error('Ecomaxx:InvalidInput','Campaign day 1..7 and logical responsibility flag required.');
end
% A Boolean alone gives no count. Legacy calls keep their unpenalized score.
penalty=0;
if nargin < 4
    missingCount=NaN;
else
    eco_check(missingCount,'missing responsibilities',true);
    if responsibilitiesComplete ~= (missingCount == 0)
        error('Ecomaxx:InvalidInput','Responsibility flag and missing count disagree.');
    end
    penalty=min(1,C.penaltyPerMissingResponsibility*double(missingCount));
end
labels={'Electricity','Direct water','Lifecycle water','Transport carbon','Dietary carbon'};
keys={'energyKWh','directWaterL','lifecycleWaterL','transportCarbonKgCO2e','foodCarbonKgCO2e','controllableApplianceKWh'};
S=struct('score',NaN,'environmentalScore',NaN,'missingCount',missingCount, ...
    'responsibilityPenalty',penalty, ...
    'categoryScores',nan(1,5),'categoryNames',{labels}, ...
    'tiers',{{'Unavailable','Unavailable','Unavailable','Unavailable','Unavailable'}}, ...
    'rank','Unavailable','targetMet',false,'passed',false,'star',false, ...
    'dataValid',false,'responsibilitiesComplete',responsibilitiesComplete,'day',day);
targetText={'Overall score >= 70','Direct water <= 145 L','Electricity <= 5.3 kWh', ...
    'Transport <= 0.52 kg CO2e','Controllable appliance energy <= 1.87 kWh', ...
    'Electricity <= 5.3 kWh AND water <= 145 L AND transport <= 0.52 kg CO2e','Overall score >= 80'};
S.targetDescription=targetText{day};
if ~isstruct(D) || ~isscalar(D) || ~all(isfield(D,[keys {'dataComplete','requiredActionsPresent'}])) ...
        || ~isequal(D.dataComplete,true)
    return
end
x=zeros(1,numel(keys));
for i=1:numel(keys)
    v=D.(keys{i});
    if ~isnumeric(v) || ~isreal(v) || ~isscalar(v) || ~isfinite(v) || v<0, return; end
    x(i)=v;
end
S.dataValid=true;
[~,~,R]=eco_reference();
for i=1:5
    S.categoryScores(i)=curve(x(i),R(:,i));
    if x(i)<=C.lowTierMax(i)+C.tolerance
        S.tiers{i}='Low';
    elseif x(i)<=C.moderateTierMax(i)+C.tolerance
        S.tiers{i}='Moderate';
    else
        S.tiers{i}='High';
    end
end
S.environmentalScore=sum(S.categoryScores.*C.scoreWeights);
S.score=max(0,min(100,S.environmentalScore*(1-penalty)));
S.rank=eco_rank(S.score);
e=x(1)<=C.moderateTierMax(1)+C.tolerance;
w=x(2)<=C.moderateTierMax(2)+C.tolerance;
t=x(4)<=C.moderateTierMax(4)+C.tolerance;
switch day
    case 1, S.targetMet=S.score>=C.day1Score-C.tolerance;
    case 2, S.targetMet=w;
    case 3, S.targetMet=e;
    case 4, S.targetMet=t;
    case 5, S.targetMet=x(6)<=C.applianceTargetKWh+C.tolerance;
    case 6, S.targetMet=e&&w&&t;
    case 7, S.targetMet=S.score>=C.day7Score-C.tolerance;
end
S.passed=responsibilitiesComplete && isequal(D.requiredActionsPresent,true) && ...
    S.score>=C.minimumScore-C.tolerance && S.targetMet;
S.star=S.passed && S.score>=C.starScore-C.tolerance;
end
function s=curve(x,r)
L=r(1); M=r(2); H=r(3);
if ~(L<M && M<H), error('Ecomaxx:InvalidReference','Reference anchors must strictly increase.'); end
if x<=L, s=100;
elseif x<=M, s=100-30*(x-L)/(M-L);
else, s=max(0,70*(H-x)/(H-M));
end
end
