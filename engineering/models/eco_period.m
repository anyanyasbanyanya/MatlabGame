function P = eco_period(days, repeatCount)
% sum unique selected days, or repeat a single model day N times.
% A forecast is NOT a campaign attempt and must never unlock days.
if nargin<2, repeatCount=1; end
eco_check(repeatCount,'repeat count',true);
if ~isstruct(days) || isempty(days) || repeatCount<1 || (repeatCount~=1 && numel(days)~=1)
    error('Ecomaxx:InvalidInput','Supply one day to repeat, or an array of days to sum.');
end
keys={'energyKWh','directWaterL','lifecycleWaterL','transportCarbonKgCO2e', ...
    'foodCarbonKgCO2e','electricityCarbonKgCO2e','carbonKgCO2e'};
P.days=numel(days)*repeatCount;
P.dataComplete=false;
for k=1:numel(keys), P.(keys{k})=NaN; end
P.mode='aggregate'; if repeatCount>1, P.mode='forecast'; end
if ~all(isfield(days,[keys {'dataComplete'}])) || ~all([days.dataComplete]), return; end
for k=1:numel(keys)
    f=keys{k}; v=[days.(f)];
    if numel(v)~=numel(days) || ~isreal(v) || any(~isfinite(v)) || any(v<0), return; end
end
for k=1:numel(keys), f=keys{k}; P.(f)=sum([days.(f)])*repeatCount; end
P.dataComplete=true;
end
