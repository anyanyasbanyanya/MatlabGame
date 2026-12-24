# Task 005 — Daily routines, responsibilities and location transitions

Start `ecomaxx_game` from the repository root in MATLAB. Choose **Start campaign**, enable developer mode and select an available day. See the [campaign guide](CAMPAIGN.md) and [apartment controls and tests](APARTMENT.md).

## Play one day

1. Walk with WASD or arrows. Use E beside the shower for morning hygiene and at the stove or oven for breakfast. T lists responsibilities and L opens the log. Neither costs time.
2. Use E at the main entrance to choose transport. You can skip any morning task. Arrival by 09:00 inclusive **and** attending class satisfy on-time attendance. Arriving late leaves campus activities available.
3. On campus press E for each menu action. Attend class, have lunch and select return to choose transport home. Cancel or close any list to stay put. T and L still work between menus.
4. Back at (22, 29), use the stove or oven for dinner. The apartment and F1–F4 view are preserved. Only one round trip is available.
5. Use E at the bed in either apartment phase. Cancel to continue or confirm to freeze the day, even with missing tasks. Choose your next action from the [campaign completion dialog](CAMPAIGN.md).

## Developer configuration and SE2 integration

`ecomaxx_daily_config` supplies temporary gameplay values. Its development flag defaults to true for this prototype. Set it false before initialization to disable all fixtures, including transport. The shower, microwave, TV and computer remain available. No complete production scenario exists yet.

| ID | Developer placeholder | Minutes |
| --- | --- | --- |
| -1 | Breakfast | 10 + recipe cooking minutes |
| -2 | Outbound walking / bus / car | 30 / 20 / 15 |
| -3 | Class | 60 |
| -4 | Lunch | 15 |
| -5 | Return walking / bus / car | 30 / 20 / 15 |
| -6 | Dinner | 10 + recipe cooking minutes |

- `ecomaxx_game_state(startMinutes, config)` snapshots configuration for one session. Defaults are 07:00 and the developer configuration. Keep fixture IDs unique and negative, with matching option and minute vectors. Rules pair a label with the activity ID, event phase and optional on-time condition. Each has one flag in `state.completed` that stays true once earned.
- `ecomaxx_choose_activity` and `ecomaxx_university` return the existing activity result format. `[state, message] = ecomaxx_process_activity(state, result)` accepts matching confirmed options. Cancellations are silent. Unavailable options, wrong phases and cutoff violations leave state unchanged. Trips use transient outbound and return phases inside one call, logging the departure location and selected mode once. Outbound arrival sets `arrivalMinutes`.
- The log schema stays unchanged. Resolve positive apartment and negative fixture IDs with `ecomaxx_resolve_activity(state.config, id)`. Exclude entries with engineeringStatus `developer placeholder` (shown as [DEV]) from validated results. Accepted showers record heating electricity, direct water and electricity-related carbon. Microwave, TV and computer entries record active electricity, zero direct water and electricity-related carbon.
- `ecomaxx_finish_day(state, confirmed)` freezes the last action time. `ecomaxx_responsibility_lines(state)` formats the checklist or summary. The temporary cutoff is 26:00 on the same extended clock as Task 004. Activities may end exactly at the cutoff. Campus visits must leave time for the fastest route home. At the limit movement to bed remains free. No midnight rollover or automatic Day 2 occurs. Future integration should retain the final action timestamp and account separately for the interval to the next scheduled wake time once overnight loads and campaign rules are defined.

## Local MATLAB checks for SE1

Run all five tests as described in APARTMENT.md and review changed MATLAB files in Code Analyzer. Then verify these paths in MATLAB.

- Follow the walkthrough with a short shower, cold sandwiches for breakfast and dinner, bus out and car home. Expect 07:35 arrival, 09:05 return and 09:15 after dinner. Verify seven calculated rows and all six responsibilities complete.
- Try Cancel and window close on both trips, the campus menu, T, L and the bed. Press keys repeatedly during dialogs. Verify no duplicate rows, no movement behind dialogs and immediate keyboard focus afterward. Check artwork, collision, E/L/T and F1–F4 again after returning.
- In a fresh game take five long showers and walk to arrive at 09:10. Attend class, have lunch and return. Check late attendance and missing breakfast. Separately end before taking any activities and confirm the summary shows 07:00 and offers Retry Day and Campaign Menu.
