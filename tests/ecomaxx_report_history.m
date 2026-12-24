function campaign = ecomaxx_report_history()
    % Independent of the live session. Finish every fixture through campaign state.
    campaign = ecomaxx_campaign_state('new',false);
    [~,profiles] = eco_reference();
    selected = [1 2 1 2 1 2 1];
    % Failure, retry, better replay, tie, failed replay, abandonment.
    for profile = [3 2 1 1 3]
        campaign = ecomaxx_finish_profile(campaign,1,profiles{profile});
    end
    [campaign,state] = ecomaxx_campaign_state('start',campaign,1);
    campaign = ecomaxx_campaign_state('abandon',campaign,state.attemptId);
    for day = 2:7
        campaign = ecomaxx_finish_profile(campaign,day,profiles{selected(day)});
    end
end
