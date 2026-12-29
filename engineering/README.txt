Ecomaxx | Engineering models and validation

From the engineering directory in MATLAB, run

    addpath('models','tests')
    demo_engineering
    test_ecomaxx_engineering
    test_eco_reference_csv

The reference test compares 51 numerical values across three profiles
in data/reference_scenarios.csv. From the project root in a disposable
copy, run python3 engineering/tests/check_reference.py and compare the
regenerated CSVs byte for byte with the originals.

docs/ENGINEERING.txt documents equations, units, assumptions, attribution
and sources. docs/INTEGRATION.txt maps choices to events and daily results.
The coefficient register, ingredient factors and meal catalogue are in
data/. The model parameters are in models/eco_constants.m.

Numerical agreement establishes reproducibility. Formal ME1 and ME2
approval of the provisional coefficients, recipe proxies, continuous
lighting, wash assumptions and reference profiles is undocumented.
Washer energy, water and duration combine different load conditions.
These illustrative estimates do not establish measured consumption.

The original evidence label in ingredient_factors.csv and its generator
refers to the earlier Markdown edition of docs/ENGINEERING.txt. The source
register and provisional global proxy qualifications are preserved there.
