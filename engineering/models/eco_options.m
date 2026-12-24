function options=eco_options(kind,location)
% Options for native MATLAB listdlg. Returned choice codes are stable within
% this review API; they do not replace game interaction IDs.
if nargin<2, location='home'; end
C=eco_constants();
switch kind
    case {'shower', 'microwave', 'tv', 'computer', 'stove', 'oven', 'class', 'sink'}
        minutes = eco_minute_choices(kind);
        values = num2cell(minutes);
        switch kind
            case 'shower'
                labels = {'Short', 'Medium', 'Long'};
            case 'microwave'
                labels = {'Short warming', 'Medium warming', 'Long warming'};
            case 'class'
                labels = {'No laptop', 'Laptop for 30 minutes', 'Laptop for entire class'};
            case 'sink'
                labels = {'Short (1 min)', 'Medium (2 min)', 'Long (3 min)'};
            otherwise
                labels = cell(size(minutes));
                for k = 1:numel(minutes)
                    labels{k} = sprintf('%d minutes', minutes(k));
                end
        end
    case {'breakfast','lunch','dinner'}
        m=eco_meals(); labels={m.name}; values=num2cell([m.id]);
    case {'commute_out','commute_return'}
        labels=C.transportNames; values={1,2,3};
    case 'kettle'
        p={'Tea','Coffee'}; fills={'minimum fill','typical fill','full kettle'};
        labels=cell(1,6); values=cell(1,6); n=0;
        for d=1:2
            for f=1:3
                n=n+1;
                labels{n}=sprintf('%s - %s (%g L)',p{d},fills{f},C.kettleFillL(f));
                values{n}=[d f];
            end
        end
    case 'washer'
        labels={'One eco wash'}; values={1};
    case 'toilet'
        labels={'Flush'}; values={1};
    case 'dishwashing'
        labels={'Basin','Tap off while scrubbing','Running tap'}; values={1,2,3};
    otherwise
        error('Ecomaxx:UnknownAction','No options for this action.');
end
for j=1:numel(values)
    r=eco_event(kind,values{j},location);
    options(j)=struct('label',labels{j},'choice',values{j},'durationMinutes',r.durationMinutes); %#ok<AGROW>
end
end
