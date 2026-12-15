# Task 006 — Seven-day campaign and developer-mode progression

Run `ecomaxx_game` from the repository root in MATLAB. Choose **Start campaign**, confirm **Enable developer mode** and select Day 1. The campaign menu shows each day's theme, status and attempt count. Complete the [daily routine](DAILY_ROUTINE.md) and confirm at the bed to freeze the day and see the summary. Use **T** and **L** to revisit the summary and activity log. **Retry day** starts a fresh attempt of the same day. **Campaign menu** returns to the day list.

Every started day counts toward its attempt total. During an unfinished day, **Campaign menu**, **Esc** and the gameplay window's close button all ask whether to abandon the attempt. Confirming discards the daily state and keeps the attempt count. The history contains every finished attempt, including early finishes with missing responsibilities. Abandoned attempts leave no finished history entry and grant no progress. The main menu keeps the current campaign available until **Exit** or window close. Closing the main menu ends the session and discards its in-memory data.

All seven days use the Task 005 developer fixtures. Their varied themes are provisional. Satisfying every mandatory responsibility in developer mode completes the day for campaign progression and unlocks the following day when one exists. Successful completion of Day 7 finishes the developer campaign. Previously unlocked and completed days remain playable, and later failures preserve all progress and history.

Production progression requires mandatory responsibilities, a minimum sustainability score and the primary environmental target. The last two evaluations are unavailable. Developer completion records the responsibility outcome for gameplay testing. The campaign provides no environmental scores, ranks, target calculations or weekly report.

## Module interfaces and changed files

| File | Role |
| --- | --- |
| `ecomaxx_game.m` | Main menu, developer-mode opt-in and in-memory campaign session. |
| `ecomaxx_campaign_menu.m` | Seven-day selector. Returns an available day number or zero for the main menu. |
| `ecomaxx_campaign_days.m` | Day numbers, names and themes, starting minutes and per-day configuration. Edit each day's `config.deadline`, `config.rules` and `config.activities` to change the schedule and responsibilities. |
| `ecomaxx_campaign_state.m` | Graphics-independent campaign transitions and finished-attempt history. |
| `ecomaxx_play_day.m` | The existing apartment and university gameplay with campaign navigation and a completion callback. A new figure and bedroom spawn are created for each attempt. |
| `tests/test_ecomaxx_campaign.m` | Graphics-independent campaign regression tests. |
| `DAILY_ROUTINE.md`, `APARTMENT.md` | Campaign entry point and regression instructions. |

`ecomaxx_campaign_state` uses value structs. Keep the returned campaign after each transition.

- `campaign = ecomaxx_campaign_state('new', developerMode)` initializes seven days with Day 1 unlocked. Pass a logical scalar. A false value disables developer fixtures for attempts and keeps production progression unavailable.
- `[campaign, daily] = ecomaxx_campaign_state('start', campaign, dayNumber)` starts an available day using its configuration and increments its count. The daily state has a campaign-local `attemptId`. Starting a locked or out-of-range day or starting while an attempt is active raises an error.
- `[campaign, attempt] = ecomaxx_campaign_state('finish', campaign, daily)` records the active attempt after `ecomaxx_finish_day` marks its daily phase completed. The result includes day number, final minutes, the activity log, responsibility labels and flags, mode, and progression results. Missing score, target and production results are marked `Unavailable`. Unfinished, repeated and stale submissions return an empty result.
- `campaign = ecomaxx_campaign_state('abandon', campaign, attemptId)` clears the matching active attempt. A stale ID leaves the campaign unchanged.

## Automated checks

From the repository root, run these graphics-independent suites in GNU Octave:

```sh
octave --quiet --eval "addpath('locations','tests'); test_ecomaxx_movement; test_ecomaxx_apartment; test_ecomaxx_interactions; test_ecomaxx_game_state; test_ecomaxx_daily_routine; test_ecomaxx_campaign"
```

## Local MATLAB verification for SE1

Run the six tests in MATLAB with `addpath('locations','tests')`. Review the changed MATLAB files in Code Analyzer, then run `ecomaxx_game`.

1. Open **How to play**. Cancel the developer-mode prompt and verify the main menu remains open. Enable developer mode and verify Day 1 is playable, Days 2–7 are disabled and the attempt counts start at zero.
2. On Day 1, check the bedroom spawn at (8, 9), the 07:00 HUD and the empty log. Test movement, collisions, F1–F4 and E, T and L. Open and close the activity dialogs with keys and the mouse. Check that the player stays still behind dialogs and keyboard input resumes afterward.
3. Cancel a request to abandon and check that play resumes with the same clock, player position and log. Confirm abandonment from the campaign button, Esc or the window close button. Check that the count increases for each start, Day 2 remains locked and retry restores the fresh spawn and HUD. Repeat a leave from campus.
4. Finish an incomplete attempt at the bed. Reopen T and L, confirm the day stays frozen and use **Retry day**. Then follow the full routine with a short shower, bus out and car home. Verify 07:35 arrival, 09:25 final time, seven logged activities and six completed responsibilities. Check the developer completion message and available Day 2 when you return to the menu.
5. Replay Day 1 and finish with missing responsibilities. Verify Day 1 stays completed and Day 2 stays unlocked. Complete Days 2–7 and check the developer campaign completion message and replay availability. Check for a single gameplay figure and a single response per key across attempts, then exit from the main menu.
