# Engineering specification — review draft v0.1
21 December 2026 | ENGI402 | Ecomaxx

## Scope and accounting boundary
One fictional student, one apartment, one university round trip per day. Environmental totals cover 24 h; the action-based game clock starts 07:00 (420 min), ends no later than 26:00 (1560 min), with university arrival by 09:00 inclusive. Each event advances integer minutes once. Passive loads do not advance the game timer. Food and drink lifecycle water are separate from direct water. Electricity is in kWh; water in L; carbon in kg CO2e. Grid and food factors approximate lifecycle emissions, travel factors approximate direct operational emissions; combined score is a simplified footprint, not comprehensive LCA. Water utility energy, fuel production for transport, vehicle manufacture, non-modelled appliances, milk/sugar/oil/seasonings, campus infrastructure, and hot washing water outside specified activities are excluded; no assertion that these impacts are zero in reality. Cyprus is an illustrative grid geography, not a confirmed island-wide factor. No new experimental measurements are claimed.

## ME1 equations and agreed working parameters

| Model | Equation | Constants / assumptions |
|---|---|---|
| Refrigerator | E = (200/365) N | 200 kWh/year, rounded model benchmark; submitted 150 W informational only; fixed 24 h |
| Lighting | E = 4 x 10 x 1440/60000 per day | four 10 W LEDs, always on incl. overnight; bedroom 1, bathroom 1, living room 2; no controls |
| Active appliances | E = P_W x t_min / 60000 | microwave 1000, TV 120, desktop incl monitor 300, laptop 65, stove 1500, oven 1200 W |
| Standby | E = P_standby x (1440 - total active minutes)/60000 | microwave clock 2 W, TV 3 W, computer 5 W; always plugged in; laptop standby excluded |
| Water heating | E = rho V c (Tfinal-Tinitial)/(3600 eta) | rho=1 kg/L; c=4.186 kJ/(kg K); inlet 20 C; kettle 100 C, eta=.85; shower 38 C, eta=.90 |
| Kettle timer | ceil(60 E / 2.2) | rated 2200 W; do NOT use rounded time to charge again |
| Washer | E=.50 n | 45 L/cycle, timer 174 min; rounded representative Eco programme, not an exact same-load lab test |
| Transport | C=d f | one-way 2.5 km, car 0.170, bus 0.104, walk 0 kg CO2e/passenger-km; 15/20/30 min; car single occupant; taxi deadheading excluded |
| Electricity carbon | C=0.50 E | rounded Cyprus reference; carbon counted once |
| Food carbon | C=sum(m_kg f_kgCO2e/kg) | fixed meals and beverages, excluding cooking electricity already counted in daily E |

Retained ME1 submitted power values: LED, microwave, TV, desktop, laptop, kettle plus microwave/TV/desktop standby. No use of the original 15-appliance table for excluded appliances. Stove and oven effective powers, temperature, efficiency, refrigerator profile and washer profile are proposed. Oven effective time includes preheating. Cooking presets represent simulation time, not food safety instructions. The original 5 km trip and 0.25 kg CO2/km car benchmark were changed to preserve the existing 30-min walk time and use an approximately comparable car factor. Transport IDs retained: 1 car, 2 bus, 3 walk. The earlier worse-tier overall rule is replaced by the proposed five-category mean.

## ME2 equations and decisions

| Model | Equation | Constants / assumptions |
|---|---|---|
| Shower | V=7.9 t | 5/10/20 min; one shared water result used by ME1 |
| Bathroom sink | V=3.8 t | 1/2/3 min, cold water |
| Toilet | V_day=6 max(4,n) | 6 L per flush; one minute per explicit action; add only missing baseline water (four ordinary flushes attributed each day) |
| Dishwashing | V=(3/12) V_original | original 30/38/142.5 L for 12 settings; new 7.5/9.5/35.625 L per three-setting game session; 5 min task duration; linear scaling assumption |
| Food prep | V=5 n | one basin session for meals containing produce; counted in recipe |
| Pasta | V=10 m_kg | 85 g dry -> .85 L |
| Rice | V=2 (m_g/185) .25 | 75 g dry -> .2027027 L |
| Kettle | V_direct=boiled fill | .25/.585/1.7 L; tea .25 L, coffee .125 L; excess = filled minus drunk; unused water not reused in MVP |
| Washer | V=45 n | fixed per cycle; shared with ME1 |
| Lifecycle food | WF=sum(m_kg f_L/kg) | direct and lifecycle kept separate |
| Lifecycle drinks | WF=30 L/tea or 140 L/coffee | dry tea 2 g at 17.6 kg CO2e/kg, ground coffee 10 g at 16.8 kg CO2e/kg; both assumed masses |

The original ME2 reference scenarios (75.7 / 182.91 / 342.3 L and 95/185 L thresholds) described a different scope and must not be used by the revised game. ME2 report and PDF code were reviewed, but this package adapts their equations rather than reproducing the PDF source wholesale; report claims Octave test, not MATLAB verification. Original models' alternate factors are deferred. Historic 5 L bowl, water-to-rice volumes and dry portion masses need validation.

## Meal catalogue
Each serving is fixed and selected by numeric recipe ID independent of interaction ID. Ingredients and weights appear in data/meal_catalogue.csv and eco_meals.m. Stove/oven use effective powers. Electricity, direct water, food lifecycle water and food carbon are computed from ingredients and recipe. Food preparation energy (campus allocation or apartment) is included in total E; never separately log a second cooking event for the same meal. Dishwashing is a separate action. A standalone stove/oven event represents additional heating unrelated to meal presets. A cafeteria lunch takes 15 game minutes irrespective of preparation time because it is prepared offscreen; same allocated per-serving values as home. No claim these are dietary recommendations or nutritionally equivalent.

| Recipe ID | Ingredients (g) | Stove min | Oven min | Home time min |
|---|---|---:|---:|---:|
| 1 | bread 100, cheese 40, tomato 100 | 0 | 0 | 10 |
| 2 | eggs 100, bread 80 | 5 | 0 | 15 |
| 3 | dry pasta 85, tomato 150 | 15 | 0 | 25 |
| 4 | dry rice 75, chicken 100, vegetables 150 | 25 | 0 | 35 |
| 5 | potato 250, cheese 50 | 0 | 45 | 55 |
| 6 | beef 100, bread 80, tomato 100 | 15 | 0 | 25 |

All cooking/eating times are provisional game parameters. Meal carbon = food lifecycle + grid factor x meal electricity. At daily aggregation, add **only food carbon** to total grid carbon, not meal total carbon.

## Daily aggregation and scoring
Sum one record per confirmed action. Add fridge and lighting once, residual standby once per device, toilet baseline top-up only if fewer than four flushes. Unknown/pending events require explicit incomplete status (no passing score). Scope excludes water supply emissions. D.carbonKgCO2e = D.energyKWh x 0.50 + D.transportCarbonKgCO2e + D.foodCarbonKgCO2e. Food carbon includes black tea/coffee ingredient carbon. D.controllableApplianceKWh = daily energy - refrigerator - lighting - shower heating (includes residual standby, cooking and campus allocated energy).

Five equally weighted categories E, direct water, lifecycle water, transport carbon, dietary carbon. Score curve: 100 at/below low reference L, 70 at typical M, 0 at/above high H; linear between anchors, clamped to [0,100]. Anchors recalculated via eco_reference (never round internally). Overall score = mean of five. Electricity carbon not scored separately, to avoid rewarding the same electricity saving twice; combined carbon is descriptive. Rounded descriptive thresholds:
| Metric | Low <= | Moderate <= |
|---|---:|---:|
| Electricity | 3.2 | 5.3 |
| Direct water | 90 | 145 |
| Lifecycle water | 1005 | 1330 |
| Transport carbon | 0 | .52 |
| Dietary carbon | 2.4 | 3.3 |

Values above the moderate limit are High. These are game calibration values, not public sustainability standards. Source data must be complete, mandatory responsibilities must pass (SE1 authoritative), overall score >=60, AND day-specific target:
| Day | Theme | Target |
|---|---|---|
| 1 | A Sustainable Start | Score >=70 |
| 2 | Every Drop Counts | Direct water <=145 L |
| 3 | Powering Down | Energy <=5.3 kWh |
| 4 | The Green Commute | Transport <=.52 kg |
| 5 | Smart Living | Controllable energy <=1.87 kWh |
| 6 | Finding Balance | Energy <=5.3 AND water <=145 AND transport <=.52 |
| 7 | The Final Challenge | Score >=80 |

Ranks Bronze 60–<75, Silver 75–<90, Gold >=90; one optional star per day for a successful score >=90. The campaign average uses seven best successful scores and first best result on ties; a failed replay cannot displace success. Weekly totals use those same seven selected results. Forecasts are not played attempts and do not unlock campaign progress.

Reference definitions: low breakfast eggs, lunch pasta, dinner sandwich, walk both ways, shower 5, no TV/PC/laptop/microwave/washer, one minimum tea, 1 basin wash, 2 one-minute sink events, four toilet flushes. Typical sandwich/chicken-rice/pasta, bus both ways, shower 10, TV/PC 60 each, laptop 30 of class, microwave 3, two typical-fill teas, 1 tap-off wash, 2 two-minute sink events, four flushes. High sandwich/burger/baked potato, car both ways, shower 20, TV/PC 120 each, laptop 60, microwave 5, three full-kettle teas, washer 1, running-tap wash, 2 three-minute sink events, four flushes. All use 60-min class, daily passive loads. Model options for all three have time budget within game; live clock/attendance still must be tested. CSV gives independent expected outputs.

## Sources and evidence register
- Original files supplied by team: me1_energy_carbon(1).m (power/standby and initial transport/tiers); ME2_Water_Lifecycle_Models_Summarized_BW-1.pdf (flow, cooking, drinks, WFN factors, measurement limitations), me2 water models-1.pdf (printed code); ECOMAXX_ME1_Week5_Instructions.pdf; Ecomaxx Project Rebrand & Architecture Specification.pdf; Ecomaxx_ME1_ME2_SE2_Context_Handoff.docx; SE2_Integration_Instructions.pdf; supervisor eight-week schedule.
- Refrigerator benchmark: EU EPREL Electrolux LNA6LE14S, 203 kWh/year (215 L): https://eprel.ec.europa.eu/screen/product/refrigeratingappliances2019/2629435 ; Haier 216 kWh: https://eprel.ec.europa.eu/screen/product/refrigeratingappliances2019/2568428 . 200 is a proposed rounded value, not market mean.
- Washer: EU EPREL Powerpoint P35149SKW-A, 0.494 kWh and 45 L weighted eco 40-60, half load 2:54: https://eprel.ec.europa.eu/screen/product/washingmachines2019/2040766 . Representative values, not same-load measured triple.
- Transport: UK DESNZ 2025 methodology table 25 average bus 0.10385 kg CO2e/passenger-km https://assets.publishing.service.gov.uk/media/6846b0870392ed9b784c0187/2025-GHG-CF-methodology-paper.pdf ; Merton inventory petrol car ~0.165 kg CO2e/km https://www.merton.gov.uk/sites/default/files/2026-01/Merton%202025%20GHG%20inventory%20report_v4_FINAL_clean.pdf ; 0.170 rounded comparative benchmark not local measurement.
- Grid: Ember 2025 via OWID electricity mix lifecycle carbon intensity (Cyprus 489 g CO2e/kWh): https://ourworldindata.org/grapher/electricity-mix?frequency=annual&metric=carbon_intensity&source=total&tab=chart ; rounded 0.50; check applicability to chosen simulation location and supply.
- Toilet: US EPA standard 1.6 gpf ~6.1 L https://www.epa.gov/watersense/residential-toilets ; 6 L rounded assumption.
- Food carbon: Poore & Nemecek (2018), global product averages, OWID https://ourworldindata.org/grapher/ghg-per-kg-poore?tab=table . Bread and pasta use wheat/rye proxy; beef assumes beef-herd factor (not mixed herd), chicken poultry proxy. Dry/cooked and product attribution require ME verification.
- Drink carbon: Clark et al. (2022), OWID specific food products https://ourworldindata.org/grapher/food-footprints?by_stage=combined&impact=carbon&unit=per_kg&view_type=specific_food_product ; dry mass assumptions, black beverages.
- Water footprint examples: Water Footprint Network Hoekstra 2008 global examples bread, cheese, etc https://www.waterfootprint.org/resources/Hoekstra-2008-WaterfootprintFood.pdf ; egg and chicken https://www.waterfootprint.org/time-for-action/what-can-consumers-do/ ; beef https://tools.waterfootprint.org/product-gallery/details.php?product=3 ; retained ME2 crop/tea/coffee values cited in report. Global green+blue+grey water footprint not household tap usage. No claim that choices are nutritionally interchangeable or represent local farming.
