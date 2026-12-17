"""Run after make.py. Check palm clearance and attachment along the flip."""
from make import *
from look import EmbreeScene,TriangleMesh
def mesh(name):
    packet=json.loads((out/'parts.json').read_text())
    return L.collect([(i,'velvet',np.asarray(x),np.asarray(t),b) for i,b,x,t,uv in packet if b==name])[:2]
def meets(a,f,b,t):
    world=EmbreeScene()
    shape=TriangleMesh(world,b.astype('f'),t)
    x=a[f].reshape(-1,3)
    rays=np.roll(a[f],1,axis=1).reshape(-1,3)-x
    h=world.run(x.astype('f'),L.unit(rays).astype('f'),output=True)
    return np.count_nonzero((h['primID']>=0)&(h['tfar']<=np.linalg.norm(rays,axis=1)))
light,t=mesh('Pulse')
cuff,k=mesh('Cuff')
def crossings(v,t):
 a,b,c=v[t].transpose(1,0,2)
 found=set()
 for i,tri in enumerate(t):
    for x,y in zip(tri,np.roll(tri,1)):
        if x>=y:continue
        d=v[y]-v[x]
        h=np.cross(d,c-a)
        det=np.einsum('ij,ij->i',b-a,h)
        s=v[x]-a
        u=(s*h).sum(1)
        q=np.cross(s,b-a)
        vv=q@d
        r=((c-a)*q).sum(1)
        bary=np.stack([u,vv,det-u-vv,r,det-r],1)
        hits=np.where(((np.min(bary,1)>1e-11)|(np.max(bary,1)<-1e-11))&(t!=x).all(1)&(t!=y).all(1))[0]
        for j in hits:found.add((int(x),int(y),int(j)))
 return found
hands=[]
for name in POSES:
    hand,f=mesh(name)
    assert not crossings(hand.astype(float),f),name
    assert meets(light,t,hand,f)>0
    assert np.ptp(hand[:,0])<.96
    assert len(f)+len(t)+len(k)<=600
    hands.append(hand)
    print(name, np.ptp(hand,axis=0).round(3),np.min(hand[:,2]))
assert np.ptp(hands[-1][:,0])>1.16*np.ptp(hands[0][:,0])
# Track the same fingertip vertices through the curl. Their height changes.
tips=hands[-1][:,1]>.35
assert (hands[0]-hands[-1])[tips,2].mean()<-.06
samples=0
sweep=[cuff]
for a in np.linspace(0,1,81):
    hand=hands[round(smooth((a-.08)/.8)*(len(POSES)-1))]
    for sway,roll in [(0,0),(.24,.36),(-.24,.36),(.24,-.36),(-.24,-.36)]:
        R=Rotation.from_euler('XZ',[-(math.pi+.065-sway)*(1-a),roll*(1-a)]).as_matrix()
        p=hand@R.T+[0,-.704-.009*a,-.064-.105*a]
        assert p[:,1].max()<-.06,(a,sway,roll)
        assert meets(p,f,cuff,k)>0,(a,sway,roll)
        sweep.extend([p,light@R.T+[0,-.704-.009*a,-.064-.105*a]])
        samples+=1
print(samples,'poses connected. Triangles',len(f)+len(t)+len(k))

# Project all sampled hand poses onto the line between neighboring mounts.
# Using their combined extent also covers two paws firing independently.
size=D['scales']['heavy']/D['starterOpenWidth']
right=np.array(D['anchors'])[1::2]
axis=right[1]-right[0]
axis[1]=0
distance=np.linalg.norm(axis)
width=np.ptp(np.vstack(sweep)@(axis/distance))*size
print('Heavy pair clearance in the reference frame',round(distance-width,3))
assert width<distance
