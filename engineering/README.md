# Ecomaxx — Engineering & backend handoff
**Version:** 0.1 review draft | 21 December 2026 | ENGI402

For ME1, ME2, SE2 and SE1. This package consolidates the latest decisions from the SE1 working session. It is standalone: it does not modify the GitHub game, require a GUI, or require special MATLAB toolboxes. It supersedes earlier proposed benchmark values where explicitly noted in the engineering guide; original submitted files remain untouched.

## Start here
1. ME1/ME2: review `docs/ENGINEERING.md` and `docs/REVIEW_CHECKLIST.md`; check the assumptions and sources, then approve changes.
2. SE2: read `docs/INTEGRATION.md` for the event contract and game ID mapping. Do not copy model formulas into GUI callbacks.
3. In MATLAB, change current folder to this package's root. Run:
   ```matlab
   addpath('models','tests');
   demo_engineering
   test_ecomaxx_engineering
   ```
4. Run `test_eco_reference_csv` to compare all three profiles with the supplied scenario data. The SE1K-001 branch passed GNU Octave 9.4.0 and independent Python checks. Local MATLAB verification and engineering review are pending.

For the repository inspection, file inventory, validation results and MATLAB commands, see [the SE1K-001 implementation report](SE1K-001.md).

## Contents
- `models/eco_constants.m` — shared parameter set
- `models/eco_me1.m`, `eco_me2.m` — reusable low-level energy/carbon and water functions
- `models/eco_meals.m` — six recipes calculated from ingredient factors
- `models/eco_event.m`, `eco_daily.m` — canonical events and day totals; no UI
- `models/eco_reference.m`, `eco_score.m`, `eco_rank.m` — reference profiles, 0–100 scoring and seven targets
- `models/eco_period.m`, `eco_campaign_summary.m`, `eco_feedback.m` — forecasting, best-successful attempts, targeted advice
- `models/eco_check.m` — scalar validation; `eco_options.m` — canonical dialog options
- `tests/test_ecomaxx_engineering.m`, `demo_engineering.m` — executable MATLAB test/demo entry points
- `data/` — independently calculated expected results and input coefficient register
- `docs/` — equations, source links, assumptions, integration and review checklist, validation status

## Important
The new API intentionally uses names prefixed `eco_`. It is not a drop-in replacement of `me1_energy_carbon.m` or the proposed ME2 PDF code. The adapter from the currently confirmed engine log to this canonical interface belongs to SE2 and is not installed here. Existing engineering fields still use NaN until calculated. Missing results must never be treated as zero or passed.
