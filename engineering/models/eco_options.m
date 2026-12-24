function options=eco_options(kind,location)
% Options for native MATLAB listdlg. Returned choice codes are stable within
% this review API; they do not replace game interaction IDs.
if nargin<2, location='home'; end
C=eco_constants();
switch kind
    case 'shower'
        labels={'Short','Medium','Long'}; values={5,10,20};
    case 'microwave'
        labels={'Short warming','Medium warming','Long warming'}; values={1,3,5};
    case {'tv','computer'}
        labels={'30 minutes','60 minutes','120 minutes'}; values={30,60,120};
    case 'stove'
        labels={'5 minutes','10 minutes','15 minutes','25 minutes','30 minutes'}; values={5,10,15,25,30};
    case 'oven'
        labels={'15 minutes','30 minutes','45 minutes','60 minutes'}; values={15,30,45,60};
    case {'breakfast','lunch','dinner'}
        m=eco_meals(); labels={m.name}; values=num2cell([m.id]);
    case {'commute_out','commute_return'}
        labels=C.transportNames; values={1,2,3};
    case 'class'
        labels={'No laptop','Laptop for 30 minutes','Laptop for entire class'}; values={0,30,60};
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
    case 'sink'
        labels={'Short (1 min)','Medium (2 min)','Long (3 min)'}; values={1,2,3};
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
