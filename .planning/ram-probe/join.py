import json,sys
def q(v,p):
    v=sorted(v);return v[min(len(v)-1,int(len(v)*p))] if v else float('nan')
C=[];S=[]
for tag in sys.argv[1:]:
    c=json.load(open(tag+"-client.json"));s=json.load(open(tag+"-server.json"))
    print(tag,"lag",{k:{a:[round(x,3) for x in b] for a,b in v.items()} for k,v in c["lag"].items()},"frame",[round(x,4) for x in c["frame"]],"pieces",c["pieces"])
    r={x["n"]:x for x in c["rows"]}
    for p in s["passes"]:
        if p["n"] in r: S.append(dict(p,**{k:v for k,v in r[p["n"]].items()},tag=tag))
for cond in dict.fromkeys(p["cond"] for p in S):
    P=[p for p in S if p["cond"]==cond and p.get("closing",99)>=30]
    print("==",cond,"passes",len(P))
    for st in "AB":
        Q=[p for p in P if p["set"]==st];H=[p for p in Q if p.get("ram")];T=[p for p in Q if p["gap"]==0]
        both=[p for p in H if p["gap"]==0]
        print(f"  set {st}: {len(Q)} passes, server hits {len(H)}, screen touches {len(T)}, both {len(both)}")
    H=[p for p in P if p["set"]=="A" and p.get("ram")];T=[p for p in P if p["set"]=="B" and p["gap"]==0]
    if H:
        g=[p["gap"] for p in H];n=[p["newsGap"] for p in H if p.get("newsGap") is not None]
        print(f"  SERVER HITS (A) {len(H)}: screen also touched {100*sum(x==0 for x in g)/len(H):.0f}%; within 3 studs {100*sum(x<=3 for x in g)/len(H):.0f}%; closest gap middle {q(g,.5):.0f} worst tenth {q(g,.9):.0f}; gap when the news lands middle {q(n,.5):.0f} worst tenth {q(n,.9):.0f} (n {len(n)})")
        for lo,hi,nm in((0,60,"same way"),(60,120,"side"),(120,181,"head-on")):
            h=[p for p in H if lo<=p["angle"]<hi]
            if h: print(f"     {nm}: {len(h)} hits, touched on screen {100*sum(p['gap']==0 for p in h)/len(h):.0f}%, middle gap {q([p['gap'] for p in h],.5):.0f}")
    if T: print(f"  SCREEN TOUCHES (B) {len(T)}: server missed {100*sum(not p.get('ram') for p in T)/len(T):.0f}%")
    b=[p["r"] for p in T];a=[p["r"] for p in H]
    k=[p["check"] for p in H if p.get("check") is not None];print("  self-check: server's own poses touch",sum(x==0 for x in k),"of",len(k),"worst",max(k or [0]))
    print("  offsets of hits: A median/max",round(q(a,.5)),round(q(a,.99)),"B",round(q(b,.5)),round(q(b,.99)))
