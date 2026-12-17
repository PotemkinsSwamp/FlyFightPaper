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
hand,f=mesh('Paw')
light,t=mesh('Pulse')
cuff,k=mesh('Cuff')
assert meets(light,t,hand,f)>0
assert max(hand[:,0])-min(hand[:,0])<.96
assert len(f)+len(t)+len(k)<=600
samples=0
for a in np.linspace(0,1,81):
    for sway,roll in [(0,0),(.24,.36),(-.24,.36),(.24,-.36),(-.24,-.36)]:
        R=Rotation.from_euler('XZ',[-(math.pi+.18-sway)*(1-a),roll*(1-a)]).as_matrix()
        p=hand@R.T+[0,-.752,-.084-.1*a]
        assert p[:,1].max()<-.06,(a,sway,roll)
        assert meets(p,f,cuff,k)>0,(a,sway,roll)
        samples+=1
print(samples,'poses connected. Triangles',len(f)+len(t)+len(k))
