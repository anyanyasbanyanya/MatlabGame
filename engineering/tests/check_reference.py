"""Independent arithmetic verification; Python stdlib only.

Does not execute/translate MATLAB functions. Recompute from explicit reference
inputs and compare to expected MATLAB test assertions; regenerate CSVs.
"""
import csv
from math import isclose, ceil
from pathlib import Path
out = Path(__file__).resolve().parents[1] / "data"
ingredients = ["bread","cheese","tomato","eggs","pasta","rice","chicken","vegetables","potato","beef"]
water = [1300,5000,180,3300,1900,3400,4300,300,250,15400]
carbon = [1.57,23.88,2.09,4.67,1.57,4.45,9.87,.53,.46,99.48]
recipes = [
    ("Cheese & tomato sandwich", [100,40,100,0,0,0,0,0,0,0],0,0,1),
    ("Scrambled eggs & bread", [80,0,0,100,0,0,0,0,0,0],5,0,0),
    ("Tomato pasta",[0,0,150,0,85,0,0,0,0,0],15,0,1),
    ("Chicken & rice bowl",[0,0,0,0,0,75,100,150,0,0],25,0,1),
    ("Baked potato & cheese",[0,50,0,0,0,0,0,0,250,0],0,45,1),
    ("Beef burger",[80,0,100,0,0,0,0,0,0,100],15,0,1)]
def close(a,b):
    assert isclose(a,b,abs_tol=1e-8,rel_tol=0), (a,b)
def csvfile(name,header,rows):
    with (out / name).open("w",newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)
meals=[]
for i,(name,g,s,o,p) in enumerate(recipes,1):
    e=1.5*s/60+1.2*o/60
    d=5*p+10*g[4]/1000+2*g[5]/185*.25
    l=sum(x*y/1000 for x,y in zip(g,water))
    c=sum(x*y/1000 for x,y in zip(g,carbon))
    meals.append((i,name,"; ".join(f"{n} {v} g" for n,v in zip(ingredients,g) if v),s,o,10+s+o,15,e,d,l,c,.5*e,c+.5*e))
expected_meals=list(zip([0,.125,.375,.625,.9,.375],[5,0,5.85,5.202702702702703,5,5],[348,434,188.5,730,312.5,1662],[1.3212,.5926,.44695,1.40025,1.309,10.2826]))
for row,exp in zip(meals,expected_meals):
    for a,b in zip(row[7:11],exp): close(a,b)
csvfile("meal_catalogue.csv",["id","name","ingredients","stove_min","oven_min","home_min","campus_min","energy_kWh","direct_L","lifecycle_L","food_kgCO2e","grid_kgCO2e","total_kgCO2e"],meals)
csvfile("ingredient_factors.csv",["ingredient","lifecycle_L_per_kg","food_kgCO2e_per_kg","evidence"],[(n,w,c,"See ENGINEERING.md; provisional global proxy") for n,w,c in zip(ingredients,water,carbon)])
refs=[]
expected=[[3.19389912704808,89.7,1000.5,0,2.39595,3.99289956352404,.767359477124183],[5.20757644730952,144.9227027027,1326.5,.52,3.2388,6.36258822365476,1.86244235294118],[8.72762298325723,305.525,2412.5,.85,13.0184,18.2322114916286,3.5453]]
for i, (name,ids,sh,tv,pc,mw,lap,fill,trip,wash) in enumerate([
("Low",[2,3,1],5,0,0,0,0,.25,0,0),
("Typical",[1,4,3],10,60,60,3,30,.585,.104,0),
("High",[1,6,5],20,120,120,5,60,1.7,.17,1)]):
    n=i+1
    m=[meals[j-1] for j in ids]
    shower=7.9*sh*4.186*18/(3600*.9)
    kettle=fill*4.186*80/(3600*.85)
    standby=(3*(1440-tv)+5*(1440-pc)+2*(1440-mw))/60000
    control=sum(x[7] for x in m)+n*kettle+standby+(.12*tv+.3*pc+1*mw+.065*lap)/60+.5*wash
    e=200/365+.96+shower+control
    direct=7.9*sh+sum(x[8] for x in m)+n*fill+[7.5,9.5,35.625][i]+2*n*3.8+24+45*wash
    life=sum(x[9] for x in m)+n*30
    transport=5*trip
    food=sum(x[10] for x in m)+n*.0352
    total=e*.5+transport+food
    duration=sh+m[0][5]+15+m[2][5]+60+2*[30,20,15][i]+n*ceil(kettle/2.2*60)+4+2*n+5+tv+pc+mw+174*wash
    assert duration<=1140
    values=[e,direct,life,transport,food,total,control]
    for a,b in zip(values,expected[i]): close(a,b)
    score=[100,70,0][i]
    targets=[score>=70,direct<=145,e<=5.3,transport<=.52,control<=1.87,e<=5.3 and direct<=145 and transport<=.52,score>=80]
    passed=[int(score>=60 and t) for t in targets]
    assert passed==([1]*7 if i==0 else [1]*6+[0] if i==1 else [0]*7)
    refs.append([name,*values,e*.5,duration,score,*passed])
csvfile("reference_scenarios.csv",["profile","energy_kWh","direct_L","lifecycle_L","transport_kgCO2e","food_kgCO2e","total_kgCO2e","controllable_kWh","grid_kgCO2e","activity_min","score",*[f"day_{n}_pass" for n in range(1,8)]],refs)
print("PASS: 24 meal assertions, 21 daily numerical assertions, 3 duration budgets, 21 campaign pass/fail expectations.")
for r in refs:
    print(r)
