# every part: one of each kind of upgrade = today; then every body gets the same lift so the starter, un-upgraded, is exactly today's starter
import sys,os,itertools; sys.path.insert(0,os.path.dirname(__file__))
import upgrades_sim as up2
from upgrades_sim import *
from collections import defaultdict
for k,q in b.PART.items():
    if 'base_health' in q:
        q['base_health']+=16; q['base_turn']+=12
        q['base_speed']+=0 if q['archetype']=='slim' else (4 if k=='body_heavy_mk2' else 8)
z={'body':'body_standard','nose':'nose_0','wings':'wings_0','tail':'tail_0','weapon_mounts':['pellet','pellet',False,False],'utility':None}
for n in((0,0),(1,1),(3,0)): print('starter',n,[round(x,1) for x in stats(dict(z,up=n))])
for k in b.BODIES: print(b.PART[k]['name'],'crumpled',[round(x) for x in stats(dict(z,body=k,up=(0,0)))],'mint S',[round(x) for x in stats(dict(z,body=k,up=(3,0)))])
rnd=random.Random(4); M=900
mint=lambda r:{s:r.choice([(3,0),(2,1),(1,2),(0,3)]) for s in('body','nose','wings','tail')}
zero=lambda r:(0,0)
def field(level,up):
    pl=[[dict(plane(rnd,level),up=up(rnd)) for _ in range(12)] for _ in range(M)]
    w=b.fly(pl,[['person']*12]*M,rnd.randrange(10**6))[2]; a=w.sum(2).ravel(); l=w.sum(1).ravel(); flat=[p for r in pl for p in r]
    for s in('body','nose','wings','tail'):
        W=defaultdict(lambda:[0,0])
        for p,x,y in zip(flat,a,l): W[p[s]][0]+=x;W[p[s]][1]+=y
        print(' ',s,{b.PART[k]['name']:round(100*x/(x+y)) for k,(x,y) in sorted(W.items())},flush=True)
def duel(ua,ub,level):
    pl=[]
    for _ in range(M):
        row=[]
        for i in range(6): p=plane(rnd,level); row+=[dict(p,up=ua(rnd)),dict(p,up=ub(rnd))]
        pl.append(row)
    w=b.fly(pl,[['person']*12]*M,rnd.randrange(10**6))[2]; a=w[:,0::2,1::2].sum(); l=w[:,1::2,0::2].sum()
    return f"{100*a/(a+l):.1f}% (+-{50/math.sqrt(a+l):.1f})"
print('Mint v Crumpled L12',duel(mint,zero,12),flush=True)
print('Mint v Crumpled L1',duel(mint,zero,1),flush=True)
print('Mint v halfway (6 of 12)',duel(mint,lambda r:{s:r.choice([(1,1),(2,0),(0,2)]) if i<2 else r.choice([(1,0),(0,1)]) for i,s in enumerate(('body','nose','wings','tail'))},12),flush=True)
print('L1 all Crumpled'); field(1,zero)
print('L12 all Mint'); field(12,mint)
lost=tot=0;by=defaultdict(int)
for bo,n,w,t in itertools.product(b.BODIES,*[b.SLOTS[s] for s in('nose','wings','tail')]):
    l={'body':bo,'nose':n,'wings':w,'tail':t,'weapon_mounts':['pellet','pellet'],'utility':None}
    for s in('body','nose','wings','tail'):
        u={q:(2,0) for q in('body','nose','wings','tail')}; x=stats(dict(l,up=u)); u[s]=(3,0); y=stats(dict(l,up=u)); tot+=1
        if max(abs(i-j) for i,j in zip(x,y))<.01: lost+=1;by[bo]+=1
print('no-ops',lost,tot,dict(by))
