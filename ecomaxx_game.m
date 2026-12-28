function ecomaxx_game()
    if ~isdeployed
        projectPath = fileparts(mfilename('fullpath'));
        addpath(fullfile(projectPath, 'locations'));
    end
    normalCampaign = [];
    developerCampaign = [];

    while true
        switch mainMenu()
            case 'Start campaign'
                choice = questdlg( ...
                    'Choose a campaign mode.', 'Start campaign', ...
                    'Play campaign', 'Enable developer mode', 'Cancel', 'Play campaign');
                switch choice
                    case 'Play campaign'
                        normalCampaign = playCampaign(normalCampaign,false);
                    case 'Enable developer mode'
                        developerCampaign = playCampaign(developerCampaign,true);
                end
            case 'How to play'
                showHowToPlay();
            otherwise
                return
        end
    end

    function campaign = playCampaign(campaign,developerMode)
        if isempty(campaign)
            campaign = ecomaxx_campaign_state('new',developerMode);
        end
        dayNumber = ecomaxx_campaign_menu(campaign);
        while dayNumber > 0
            [campaign, daily] = ecomaxx_campaign_state('start', campaign, dayNumber);
            daily = ecomaxx_play_day(daily);
            dayNumber = 0;
            if strcmp(daily.phase, 'completed')
                [campaign, attempt] = ecomaxx_campaign_state('finish', campaign, daily);
                if ~isempty(attempt)
                    [lines, heading] = ecomaxx_responsibility_lines(daily);
                    choose = @(buttons) ecomaxx_show_summary(attempt, lines, heading, buttons);
                    dayNumber = ecomaxx_completion_day(campaign, attempt, choose, ...
                        @() ecomaxx_show_report(campaign.history));
                end
            else
                campaign = ecomaxx_campaign_state('abandon', campaign, daily.attemptId);
            end
            if dayNumber == 0
                dayNumber = ecomaxx_campaign_menu(campaign);
            end
        end
    end

end

function action = mainMenu()
    action = 'Exit';
    background = [.08 .10 .13];
    green = [.36 .90 .66];
    light = [.96 .97 1];
    window = dialog('Name','Ecomaxx','Units','pixels','Position',[0 0 520 400], ...
        'Color',background,'Visible','off','MenuBar','none','ToolBar','none','Resize','off');
    dashboardLabel(window,[20 290 480 70],'ECOMAXX',52,green,'center','bold');
    dashboardLabel(window,[20 262 480 30],'Daily Student Sustainability Simulation', ...
        17,[.76 .81 .87],'center','normal');

    captions = {'Start campaign','How to play','Exit'};
    colors = [green; light; light];
    for k = 1:numel(captions)
        uicontrol(window,'Style','pushbutton','Position',[90 184-(k-1)*68 340 52], ...
            'String',captions{k},'FontUnits','pixels','FontSize',18,'FontWeight','bold', ...
            'ForegroundColor',background,'BackgroundColor',colors(k,:),'Callback',@choose);
    end
    movegui(window,'center');
    set(window,'Visible','on');
    uiwait(window);

    function choose(src,~)
        action = get(src,'String');
        delete(window);
    end
end

function showHowToPlay()
    config = ecomaxx_daily_config();
    c = eco_constants();
    lines = {
        'Controls'
        'Move with WASD or the arrow keys. Press E beside an object.'
        'L opens the activity log, T shows responsibilities and P shows your footprint.'
        'The refrigerator and lights run automatically. Esc asks to leave the day.'
        ''
        'Your seven-day campaign'
        'Each day has a different target. Keep your impact low as you complete all six tasks.'
        'Shower for morning hygiene and make breakfast at the stove or oven.'
        'Leave through the door. Press E at the taxi, bus stop or crossing (walk).'
        sprintf('Arrive by %s. Press E at university for class, lunch or travel home.', ...
            ecomaxx_format_time(config.deadline))
        'Have lunch opens the cafeteria. Use E at the counter to eat or at the exit to return.'
        'Travel home, enter your apartment, make dinner and press E beside the bed.'
        ''
        'Scoring and progress'
        'Electricity, water use and emissions determine your environmental score.'
        sprintf('Each missed task costs %g%% of that original score. Your final score sets your rank.', ...
            100 * c.penaltyPerMissingResponsibility)
        sprintf('To pass, complete all six tasks, score at least %g/100 and meet the target.', c.minimumScore)
        sprintf('Pass with at least %g points to earn a star.', c.starScore)
        'Retry failed days or replay completed ones. Your best passing score is kept.'
        'You keep all unlocked days even if a replay fails.'
        ''
        'Results'
        'The daily summary explains your footprint. Charts compare it with reference profiles.'
        'After seven successful days, open the weekly charts to compare days.'};
    uiwait(msgbox(lines, 'How to play', 'modal'));
end
