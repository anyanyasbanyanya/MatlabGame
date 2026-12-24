# Task 007 review and MATLAB verification

**Awaiting SE1 verification.** The original checkout was clean on `work` at `6051e68c0909df5c8564a4cd26328f431bd10643`. PR #15 merged SE1K-009 (`dd540bd`) into `main` at `ebbd6851fdb963e308732dfb06c83f5ee156370f`. The task branch starts at that merge.

## Scope and regression plan

The gameplay callbacks pass selections through the activity processor to the engineering model. The log feeds the guides and daily calculation. Campaign state saves scored attempts and the report maps selected attempts back to history. No gameplay changes were intended. Engineering formulas, coefficients, operation order, scoring rules, thresholds, artwork, controls and tests are unchanged.

| File | Before and after | Risk and coverage |
|---|---|---|
| ecomaxx_process_activity.m | Inline checks became a local selectedChoice function. Three rejection paths share one message. One endMinutes value feeds the cutoff, log and clock. Calculated rows no longer receive temporary NaNs. A local rulePhase replaces transient writes to state.phase. | Game state, routine, kitchen, commute and meal tests cover rejection, deadlines, choice pairs and older logs. |
| engineering/models/private/eco_minute_choices.m | New private function holds eight ordered minute lists, including laptop time within class. | Check every menu against direct model calls. Include this private folder when copying the models. |
| engineering/models/eco_options.m | Read the shared lists and generate numeric appliance labels. Keep descriptive labels and special choices. | Interactions, shower, appliance, water and class tests cover labels and ordering. |
| engineering/models/eco_event.m | Replace the nested appliance switch and separate hardcoded values with the same lists. Keep location checks before validation where required. | Engineering and CSV tests cover results. Check invalid inputs and location errors. |
| ecomaxx_campaign_state.m | Replace `outcomes{1 + attempt.evaluation.passed}` with an explicit Passed/Retry branch. | Campaign and scoring tests cover successful and failed attempts. |
| ecomaxx_campaign_report.m | Split a compound filter into checks for attempt, score and footprint. Translate each selected index back to history alongside its rank and ID. | Campaign and scoring tests cover retries, skipped rows, ties and totals. |
| ecomaxx_daily_guide.m | Read the saved footprint once and name the toilet top-up separately from logged water. | Daily footprint tests cover incomplete data, passive usage and guide totals. |
| ecomaxx_activity_feedback.m | Removed the obsolete popup formatter, the only deletion. Commit 563b842 removed its gameplay call when results moved to the log. Repository searches found no direct callers, handles, tests, documented API or dynamic dispatch to it. The documented feval loop selects test files only. | Verify log details and guides manually. External private scripts outside this repository cannot be inspected. |
| docs/task-007.md | Record scope, evidence and the remaining SE1 checks. | Keep checklist open until MATLAB verification. |

For example, the shower menu used `{5,10,20}` while validation used `[5 10 20]`. Both now read `eco_minute_choices(kind)`. Neither calls the other for the definitions. The menu still asks eco_event for the actual duration.

## Decisions to preserve behavior

- Keep ME1 and ME2 handles and closures. They bind constants and expose calls such as `M.activeEnergy(powerW, minutes)`. Wrappers would add another layer. Keep eco_check, explicit metric assignments and validation names because the log renames directWaterL to waterLitres and each error identifies a metric.
- Keep duration validation and the flintmax subtraction before addition. A rounded sum can conceal overflow. Keep upgradeLog's schema checks before the loop because adding a field affects the whole structure array. Older calculated components default to zero, pending ones to NaN. No old events are recalculated.
- Keep varargin for campaign actions with different arguments and deal/orderfields for older histories. Progress still derives from saved evaluations. The strict greater-than comparison preserves earliest ties. Leave completion buttons, score text and the weekly calculator intact.
- Keep log decoding and guide validation separate. A malformed choice invalidates the daily calculation, while a legacy row can still display individual saved values. Keep dynamic fields for the four formatted metrics.
- Keep nested callbacks, picker handles, onCleanup, graphics checks and queued-key draining. Cancellation, errors and window closure require the same cleanup paths. Keep transport reordering, recipe filters and kettle choice pairs separate from minute lists.

## Evidence

| Measure | Merged baseline | Task branch |
|---|---:|---:|
| Production MATLAB files | 52 | 52 |
| Production lines | 2,289 | 2,295 |
| Production function declarations | 97 | 98 |
| MATLAB test entry points | 16 | 16 |
| Independent Python checkers | 1 | 1 |
| MATLAB Code Analyzer warnings | Unavailable | Unavailable |

Counts include tracked .m files outside both test directories, including the engineering demo, blank lines, comments and local or nested functions. The five support files under tests include helpers and a manual demo.

- GNU Octave 9.4.0 ran all 14 gameplay and two engineering test entry points before and after. All 16 passed on both runs with identical test output. Octave printed a shutdown diagnostic and exited successfully.
- An additional Octave comparison against the archived merge found exact equality using isequaln for the daily configuration, 62 options and corresponding events across 17 kinds, the mixed seven-day fixture, its report and every saved attempt's daily guide.
- In isolated copies, `python engineering/tests/check_reference.py` passed before and after with 24 meal assertions, 21 daily numerical assertions, three duration budgets and 21 campaign expectations. Three regenerated CSVs differed only by line endings. Tracked data was untouched.
- MATLAB, Code Analyzer and interactive gameplay were unavailable. Octave checks do not establish MATLAB acceptance.

## SE1 verification

Run from the repository root in MATLAB. Compare checkcode results with the merged baseline in a separate checkout, omitting the new private helper there. Check for new warnings, syntax issues, unused variables and unresolved references.

```matlab
addpath('locations');
addpath('tests');
addpath('engineering/models');
addpath('engineering/tests');
files = [dir('tests/test_*.m'); dir('engineering/tests/test_*.m')];
for k = 1:numel(files)
    [~, name] = fileparts(files(k).name);
    feval(name);
end
changed = {'ecomaxx_process_activity.m', 'ecomaxx_campaign_state.m', ...
    'ecomaxx_campaign_report.m', 'ecomaxx_daily_guide.m', ...
    'engineering/models/eco_options.m', 'engineering/models/eco_event.m', ...
    'engineering/models/private/eco_minute_choices.m'};
for k = 1:numel(changed)
    checkcode(changed{k}, '-id')
end
demo_weekly_report
ecomaxx_game
```

Use [the campaign walkthrough](../CAMPAIGN.md) for precise timings and expected totals. The mixed weekly fixture should select attempts 3, 7, 8, 9, 10, 11 and 12 and show 87.1429 points, Silver and four stars.

### A. Startup and movement

- [ ] Launch the game successfully.
- [ ] Check the main menu.
- [ ] Start a normal campaign.
- [ ] Enable developer mode.
- [ ] Verify the bedroom spawn location.
- [ ] Check apartment artwork and map dimensions.
- [ ] Move with WASD and arrow keys.
- [ ] Verify walls and furniture block movement correctly.
- [ ] Check F1–F4 developer overlays.

### B. Dialog behavior

- [ ] Press E away from objects and confirm no activity starts.
- [ ] Approach one object and check its dialog.
- [ ] Choose between multiple nearby objects.
- [ ] Cancel an interaction and verify unchanged state.
- [ ] Cancel an option and verify unchanged clock and log.
- [ ] Press E repeatedly and check for duplicate or queued dialogs.
- [ ] Verify movement resumes after dialogs close.
- [ ] Close the game window and verify cleanup, including during a dialog.

### C. Apartment activities

- [ ] Try all three shower durations.
- [ ] Check microwave options.
- [ ] Check television options.
- [ ] Check computer options.
- [ ] Check bathroom sink options.
- [ ] Flush the toilet.
- [ ] Check dishwashing options.
- [ ] Run the washing machine.
- [ ] Try both drinks and all kettle fills.
- [ ] Find all six meals through their appropriate preparation methods.
- [ ] Verify pending interactions behave as before.

### D. Daily routine

- [ ] Confirm Day 1 starts at 07:00.
- [ ] Confirm activities and verify clock increments.
- [ ] Cancel activities and verify no elapsed time.
- [ ] Check morning responsibilities.
- [ ] Try walking, bus and car in the original order.
- [ ] Verify on-time university attendance.
- [ ] Verify late attendance.
- [ ] Try all class laptop options.
- [ ] Check lunch and return transport.
- [ ] Check evening activities.
- [ ] Attempt duplicate restricted activities and verify rejection.
- [ ] Verify the daily cutoff and reserved travel time.

### E. Activity log and sustainability results

- [ ] Open the log with L.
- [ ] Check chronological ordering.
- [ ] Check start, end and duration values.
- [ ] Compare electricity with the baseline for identical actions.
- [ ] Compare direct water.
- [ ] Compare lifecycle water.
- [ ] Compare carbon and its components.
- [ ] Confirm pending values remain distinct from zero.
- [ ] Check footprint explanations, ingredients, passive electricity and toilet top-up.
- [ ] Open responsibilities with T.

### F. Day completion and campaign progression

- [ ] Pass a day and check the next unlock.
- [ ] Fail a day and check the next day stays locked without a prior pass.
- [ ] Try Retry Day.
- [ ] Try Replay Day.
- [ ] Try Next Day.
- [ ] Return through Campaign Menu.
- [ ] Abandon an attempt and check attempt counts and history.
- [ ] Confirm completed days persist in the session.
- [ ] Replay with a lower score and verify the best result remains.
- [ ] Compare scores, ranks and stars for equivalent attempts.
- [ ] Unlock and play all seven days.
- [ ] Check weekly report IDs, totals, average, rank and stars.
