# Seven-day campaign

Run `ecomaxx_game` from the repository root in MATLAB. Choose **Start campaign → Play campaign → Day 1**. **Enable developer mode** also enables diagnostic apartment overlays and test-only placeholders. Both modes use the same scores, deadlines and unlock rules. T opens responsibilities, L opens the activity log and P shows the current footprint including estimated full-day passive consumption. Movement, viewing the log and reading a guide cost no game time.

## Finishing a day

Confirm at the bed to record one finished attempt. The summary compares the day's target with your actual result, lists your responsibilities, shows four footprint totals and opens the Task 008 guide. Advice uses per-action alternatives from the engineering model. Each category contributes one fifth of the score. To pass, finish the mandatory responsibilities and required actions, have complete model data, score at least 60 and meet the displayed day target.

| Result | Summary buttons |
| --- | --- |
| Passed, Days 1–6 | Next Day, Replay Day, Campaign Menu |
| Retry, any day | Retry Day, Campaign Menu |
| Passed, Day 7 with a complete week | Weekly Report, Replay Day, Campaign Menu |

Each start gets a new attempt ID. Abandoning keeps the attempt count and discards the unfinished day. Finishing saves the activity log, footprint and full-precision evaluation together. Earlier successes continue to unlock subsequent days after a failed replay. Closing a summary returns to the selector. Exiting the main menu ends the in-memory session.

The weekly report opens from the completed selector or the successful Day 7 summary. Closing returns to the screen that opened it. For each day it selects the highest successful score, taking the earliest attempt at an exact tie. Those seven attempts supply the daily rows, average and environmental totals. History without a saved scored evaluation cannot unlock a day.

## MATLAB review

From the repository root:

```matlab
addpath('locations','tests','engineering/models','engineering/tests')
files = [dir('tests/test_*.m'); dir('engineering/tests/test_*.m')];
for k = 1:numel(files)
    [~, name] = fileparts(files(k).name);
    feval(name);
end
demo_weekly_report
ecomaxx_game
```

- **Failed Day 1.** Make tea with minimum fill at the stove, cook tomato pasta for breakfast, microwave for three minutes and confirm at the bed. At 07:29 expect a valid footprint and guide, 100 points, target met, Retry, missing responsibilities/actions and zero stars. Day 2 stays locked. Retry starts Day 1 at 07:00 with an empty log.
- **Passing Day 1.** Take a short shower, cook scrambled eggs & bread on the stove, walk to university, attend class without a laptop, have tomato pasta for lunch, walk home, prepare a cheese & tomato sandwich without heat, then confirm at the bed. Expect 07:50 arrival and 09:45 finish, 100 points against a 70-point target, Gold, one star and Next Day opening Day 2.
- **Weekly report.** The test-only demo builds an independent mixed history using accepted finishes and opens the gameplay renderer. Selected IDs are 3, 7, 8, 9, 10, 11 and 12. Odd days score 100 (Gold, star), even days 70 (Bronze). Expect 87.1429 points, Silver, four stars, 28.3983 kWh, 793.568 L direct water, 7981.5 L lifecycle water and 35.0594 kg CO2e (14.1992 electricity, 19.3002 dietary, 1.56 transport).
