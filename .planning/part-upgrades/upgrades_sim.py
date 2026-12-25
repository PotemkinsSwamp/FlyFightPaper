import sys,random,math,json; sys.path.insert(0,'D:/FlyFightPaper/tools')
import numpy as np, balance_sim as b
# per upgrade: Stronger, Steadier (health, speed, turn, lift). Classic: one kind.
c=(2,1,2,0)
UP={'body_standard':(c,c),'nose_0':(c,c),'wings_0':(c,c),'tail_0':(c,c),
'body_slim':((0,2,3,0),(3,0,0,2)),'body_slim_mk2':((0,3,0,0),(3,0,0,2)),'body_standard_mk2':((3,0,0,3),(0,2,2,0)),
'body_heavy':((8,0,0,0),(0,2,3,0)),'body_heavy_mk2':((6,0,0,0),(0,2,3,0)),
'nose_1':((0,3,0,0),(4,0,0,0)),'nose_2':((4,0,0,0),(0,2,2,0)),'nose_3':((0,3,0,0),(3,0,2,0)),'nose_4':((0,0,6,0),(4,0,0,0)),'nose_5':((4,0,0,0),(0,2,0,2)),
'wings_1':((0,3,0,0),(0,0,8,0)),'wings_2':((0,0,6,2),(2,2,0,0)),'wings_3':((0,0,9,0),(4,0,0,0)),'wings_4':((4,0,0,0),(0,2,3,0)),'wings_5':((0,0,9,0),(4,0,0,0)),
'tail_1':((0,0,9,0),(4,0,0,0)),'tail_2':((2,2,0,0),(0,0,8,0)),'tail_3':((0,0,9,0),(3,1,0,0)),'tail_4':((0,0,9,0),(4,0,0,0)),'tail_5':((4,0,0,0),(0,2,3,0))}
K=['health','speed','turn','lift']; PART0=json.loads(json.dumps(b.PART)); base=b.stats
BIG=1.0
def stats(l):
    up=l.get('up')
    if up is None: return base(l)
    old={}
    for s in('body','nose','wings','tail'):
        i=l[s]; n=up[s] if isinstance(up,dict) else up; A,B=UP[i]; old[i]=b.PART[i]; q=dict(old[i])
        for j,k in enumerate(K):
            f=('base_' if s=='body' else '')+k+('' if s=='body' else '_delta')
            q[f]=q[f]+BIG*((n[0]-1)*A[j]+(n[1]-1)*B[j])
        b.PART[i]=q
    try: return base(l)
    finally:
        for i,q in old.items(): b.PART[i]=q
b.stats=stats
ALL=lambda rnd: {'body':rnd.choice(b.BODIES),**{s:rnd.choice(b.SLOTS[s]) for s in('nose','wings','tail')}}
def plane(rnd,level):
    p=ALL(rnd); p['weapon_mounts']=rnd.choice(b.gunsets(p['body'],level)); p['utility']=rnd.choice(b.options(level)[2]); return p
if __name__=='__main__':
    z={'body':'body_standard','nose':'nose_0','wings':'wings_0','tail':'tail_0','weapon_mounts':['pellet','pellet',False,False],'utility':None}
    for n in((0,0),(1,1),(3,0)): print('starter',n,[round(x,1) for x in stats(dict(z,up=n))])
    rnd=random.Random(9); M=700
    def duel(u,v,level,tier='person',big=1.0):
        global BIG; BIG=big
        pl=[]
        for _ in range(M):
            row=[]
            for i in range(6):
                p=plane(rnd,level); f=lambda q:q(rnd) if callable(q) else q
                row+=[dict(p,up=f(u)),dict(p,up=f(v))]
            pl.append(row)
        w=b.fly(pl,[[tier]*12]*M,rnd.randrange(10**6))[2]; a=w[:,0::2,1::2].sum(); l=w[:,1::2,0::2].sum()
        return f"{100*a/(a+l):.1f}% of {a+l:.0f} (+-{50/math.sqrt(a+l):.1f})"
    mint=lambda r:{s:r.choice([(3,0),(2,1),(1,2),(0,3)]) for s in('body','nose','wings','tail')}
    for big in(1.0,2.0):
        print('size',big,'Mint v Crumpled, level 12 guns',duel(mint,(0,0),12,big=big),flush=True)
    print('Mint v Crisp(today)',duel(mint,(1,1),12),flush=True)
    print('all Stronger v all Steadier',duel((3,0),(0,3),12),flush=True)
    print('Mint v Crumpled at level 1 guns',duel(mint,(0,0),1),flush=True)
