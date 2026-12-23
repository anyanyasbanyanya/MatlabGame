# Original packaging validation

For the imported repository version and subsequent GNU Octave checks, see [SE1K-001](../SE1K-001.md).

Independent calculation: **PASS**, using Python standard library (tests/check_reference.py). Reproduces six recipes (24 assertions), three reference scenario totals (21 assertions), three duration budgets and 21 expected campaign outcomes. It generates meal_catalogue.csv, ingredient_factors.csv and reference_scenarios.csv. The reference score anchors are 100, 70 and 0 by definition; the independent check verifies the target results at these anchors, not every possible scoring input.

MATLAB standalone test suite: **NOT RUN**. MATLAB and GNU Octave were not installed in the packaging environment. The .m code was inspected, but execution, parser compatibility, Code Analyzer and actual game UI integration remain pending. The package does not claim that existing game tests have been run or that the engineer-reviewed coefficients are approved.

Reference totals (display precision only):
| Profile | E (kWh) | Direct (L) | Lifecycle (L) | Carbon (kg CO2e) | Score |
|---|---:|---:|---:|---:|---:|
| Low | 3.194 | 89.700 | 1000.5 | 3.993 | 100 |
| Typical | 5.208 | 144.923 | 1326.5 | 6.363 | 70 |
| High | 8.728 | 305.525 | 2412.5 | 18.232 | 0 |

All three activity-time totals fit the 1140-minute game window (177, 300, 642 minutes); this is not a test of the actual engine's deadline, movement, attendance or callbacks.

To reproduce: from package root run python tests/check_reference.py, then independently in MATLAB run addpath('models','tests'); demo_engineering; test_ecomaxx_engineering. Record any mismatch and fix with ME review before integration.
