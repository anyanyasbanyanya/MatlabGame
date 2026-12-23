# SE2 integration contract

## Existing engine and adapter
Keep the existing ecomaxx_process_activity state/clock/log flow, campaign state, and location transitions. The repository's stable IDs must not be changed by engineering. As of the supplied 21 December handoff, the confirmed choice has activityId, option, durationMinutes, confirmed; log also records location, startMinutes, endMinutes, durationMinutes, and engineering placeholder fields. Inspect current branch before modifying it. Map only actual confirmed actions, not developer fixtures.

| Engine ID | Canonical kind / treatment |
|---|---|
| 1 Refrigerator | Passive daily energy; opening fridge does not charge it |
| 2 Stove | standalone stove; or meal choice via routine, never both for same meal |
| 3 Bathroom sink | sink |
| 4 Shower | shower |
| 5 Washing machine | washer |
| 6 TV | tv |
| 7 Lamp (reserved) | no toggle; passive daily lights |
| 8 Bed | finish workflow; no additional footprint |
| 9 Computer | computer |
| 10 Toilet | toilet |
| 11 Microwave | microwave |
| 12 Oven | oven, or meal allocation |
| 13 Entrance | engine transition; commute only when corresponding confirmed journey occurs |
| 14 Kitchen sink | dishwashing if implemented as dishes; otherwise sink for ordinary cold tap use |
| -1 Breakfast | breakfast |
| -2 Outbound commute | commute_out |
| -3 Class | class |
| -4 Lunch | lunch |
| -5 Return commute | commute_return |
| -6 Dinner | dinner |
| Kettle (not assigned) | kettle; SE1 allocates unused ID when added |

This mapping uses the supplied context file, not a promise the latest branch uses exactly those options. The existing negative IDs are developer fixtures: SE2 must replace fixed placeholder options with actual canonical choices where necessary. Stage the new choices with SE1; don't silently change timings. No invented ID for kettle.

## Canonical action API
Use char vectors for kind and location home/campus. eco_options(kind,location) returns structs label, choice, durationMinutes; choose with listdlg and pass the actual choice, not displayed index. eco_event returns the same integer duration and engineering fields. All amounts are nonnegative. IDs for recipes 1–6, car/bus/walk 1/2/3, dishwasher method 1/2/3, kettle [drinkID fillID] tea/coffee 1/2 and fill 1/2/3. Shower, microwave, TV, computer, class, stove, oven and sink choice is numeric minutes, not an index. Washer and toilet choice 1. See eco_options for the exact labels and durations.

Example native dialog (illustrative adapter fragment, not a replacement engine):
```matlab
opts = eco_options('dinner','home');
[idx,ok] = listdlg('PromptString','Choose a meal', ...
    'SelectionMode','single','ListString',{opts.label});
if ok
    r = eco_event('dinner',opts(idx).choice,'home');
    % Supply durationMinutes to the existing engine to validate time,
    % then append r ONLY if the engine accepts and commits the action.
end
```

If cancelled, invalid, deadline exceeded, unavailable or rejected by engine: no analysis event, no time mutation, no footprint. Make a transaction with the engine's existing acceptance criteria; do not treat a message alone as a commit signal. Preserve stable choice code and canonical kind/location on the committed record or in a deterministic companion log. Assert recorded end-start and duration agree with r.durationMinutes. Clock is 07:00..26:00; class location campus; arrival no later than 09:00 inclusive; engine owns schedule, responsibilities, navigation and bed acceptance. Passive loads account for 24 hours regardless of early finish or real time spent on screen. Campus lunch has 15 game minutes, but allocated per-serving impacts.

## End-of-day and reporting
```matlab
D = eco_daily(normalizedConfirmedEvents, allMapped);
S = eco_score(D,campaignDay,responsibilitiesComplete);
F = eco_feedback(D);
```
Only set allMapped true when every confirmed footprint-generating action is mapped, all other records are known transitions/zero-impact controls, and no placeholder, pending or invalid data remains. Do not ignore unknown records. NaN/unavailable must stay unavailable; partial totals may be shown only explicitly labeled as partial, never scored. eco_daily recomputes from canonical kind/choice/location/durationMinutes; it neither trusts cached event emissions nor mutates game state. Passive rows in D.breakdown are reporting-only, not extra timer actions. Keep original history immutable and store finished-attempt result/evaluation together, including failed attempts. Do not overwrite unsuccessful runs.

Graph values: energyKWh; directWaterL; lifecycleWaterL; electricityCarbonKgCO2e; transportCarbonKgCO2e; foodCarbonKgCO2e; carbonKgCO2e. Different units need separate axes; direct vs lifecycle water distinguish labels; combined carbon is a sum, not another stacked component. Use raw values for scoring, rounding only labels. Reference profiles via eco_reference; forecast repeated days via eco_period(D,n), varied days via eco_period(dayArray). Use eco_campaign_summary(attempts) for seven best successful attempts, not a forecast. Engine owns actual unlock, retries and replay; test with existing campaign modules. Never unlock from an incomplete result.

## Integration gates
1. ME1/ME2 approve constants, recipe factors, scenarios and scoring with SE1.
2. Run standalone demo and tests in MATLAB; compare CSV.
3. Build adapter on separate SE2 branch; preserve canceled/rejected log behavior. Test each dialog's valid and invalid choice and simulated time.
4. Exercise morning deadline, class, meals, return, bed, all seven days, retry, replay, weekly report, and incomplete data. Compare live runs against scenario table, including action duration and raw totals.
5. Run existing gameplay tests and MATLAB Code Analyzer; verify native dialogs and final executable. Submit review PR, not direct main changes.
