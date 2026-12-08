from shape import *
palette=dict(steel='6a6a77',silver='9595a3',pearl='afafbd',wall='231f2c',forest='005038',wing='007847',jade='00a451',light='11ee66',lime='baff77',white='fafffa',gem='00751b',glint='00b632',pine='004623',glass='006515',flash='42ff96')
rng=np.random.default_rng(41)
color=np.zeros((1024,1024,3),np.uint8);glow=np.zeros_like(color);normal=np.zeros_like(color)
y,x=np.mgrid[:256,:256]/255
uv=np.empty((len(T),3,2))
for j,(n,c) in enumerate(palette.items()):
 r=j//4*256;q=j%4*256;sl=np.s_[r:r+256,q:q+256]
 grain=nd.gaussian_filter(rng.normal(size=x.shape),.55)
 fold=np.sin(8*x+4*y)*.042+.035*np.cos(17*y-10*x)+.022*grain
 edge=np.minimum.reduce([x,y,1-x,1-y])
 if n in ['steel','silver','pearl']:
  from scipy.spatial import Delaunay
  pts=np.vstack(([[0,0],[1,0],[0,1],[1,1]],rng.random((36,2))))
  tri=Delaunay(pts);xy=np.stack([x,y],2);idx=tri.find_simplex(xy)
  tr=tri.transform[idx];bary=np.einsum('...ij,...j->...i',tr[:,:,:2],xy-tr[:,:,2])
  dist=np.minimum(bary.min(2),1-bary.sum(2))
  fold+=rng.normal(0,.03,len(tri.simplices))[idx]+.085*np.exp(-dist*80)+.08*np.cos(6*x-3*y)
  fold=.075*np.cos(np.pi*1.5*(y-.42))+.11*nd.gaussian_filter(np.random.default_rng(5+j).normal(size=x.shape),(.5,10))
 if n in ['wing','forest','pine','jade','wall']:fold=.06*np.cos(np.pi*1.5*(y-.42))+.09*nd.gaussian_filter(np.random.default_rng(5+j).normal(size=x.shape),(.5,10))
 if n in ['glass','gem','glint','pine']:
  fold+=.55*np.exp(-((x-.43+.29*y)**2+(y-.46)**2)*24)-.26*y
 value=1+fold-.16*np.exp(-edge*22)
 rgb=np.array(list(bytes.fromhex(c)))*value[:,:,None]
 if n=='white':
  t=np.clip((edge-.026)*12,0,1)[:,:,None];rgb=rgb*t+[0,255,45]*(1-t)
 if n=='glint':rgb+=np.exp(-((x-.46)**2/.022+(y-.63)**2/.006))[:,:,None]*[155,160,195]
 if n=='light':rgb+=np.exp(-((y-.5)/.22)**2)[:,:,None]*[47,35,35]
 color[sl]=rgb.clip(0,255)
 glow[sl]=dict(white=255,light=145,lime=155,jade=32,flash=110,glint=48,gem=20).get(n,0)
 if n=='wing':
  X=165+(x*256-10)*260/236;Y=19+(y*256-10)*195/236
  halo=np.zeros_like(x)
  for (a,d),(b,e),w in LAMPS:
   dx=b-a;dy=(e-d)*W
   t=np.clip(((X-a)*dx+(Y-d*W)*dy)/(dx*dx+dy*dy),0,1)
   dist=(X-a-t*dx)**2+(Y-d*W-t*dy)**2
   halo=np.maximum(halo,.65*np.exp(-dist/46)+.35*np.exp(-dist/220))
  color[sl]=np.clip(rgb+halo[:,:,None]*[0,185,-33],0,255)
  glow[sl]=(halo[:,:,None]*220).astype('uint8')
 gy,gx=np.gradient(nd.gaussian_filter(grain,2)+fold)
 kk=10 if n in ['steel','silver','pearl','wing','forest','pine','jade'] else 40
 normal[sl]=np.stack([128-kk*gx,128+kk*gy,x*0+255],2)
 for p in np.unique(P[np.array(M)==n]):
  mask=(P==p)&(np.array(M)==n)
  if n=='wing':
   b=np.abs(V[T[mask]][:,:,:2]);b=((b-[165,19])/[260,195]*236+[q+10,r+10])/1024
   b[:,:,1]=1-b[:,:,1];uv[mask]=b;continue
  a=V[T[mask]];norm=np.abs(np.cross(a[:,1]-a[:,0],a[:,2]-a[:,0])).argmax(1)
  for k in set(norm):
   b=np.delete(a[norm==k],k,axis=2);b=(b-b.min((0,1)))/np.maximum(np.ptp(b,(0,1)),1e-9)
   b=(b*236+[q+10,r+10])/1024;b[:,:,1]=1-b[:,:,1]
   uv[np.where(mask)[0][norm==k]]=b
# A single continuous emerald surface with large, irregular facets.
# The last atlas tile is unused by the preserved parts.
pts=np.array([[0,0],[1,0],[0,1],[1,1],[.02,.5],[.22,.19],[.31,.47],[.26,.81],
 [.46,.04],[.51,.31],[.53,.62],[.44,.94],[.7,.12],[.76,.41],[.68,.83],[.99,.5],[.87,.68]])
pts=np.vstack((pts,np.random.default_rng(7).uniform(.06,.94,(26,2))))
tri=Delaunay(pts);xy=np.stack([x,y],2);idx=tri.find_simplex(xy)
tr=tri.transform[idx];bary=np.einsum('...ij,...j->...i',tr[:,:,:2],xy-tr[:,:,2])
dist=np.minimum(bary.min(2),1-bary.sum(2))
shine=np.exp(-((x-.36)**2/.006+(y-.65+.24*(x-.36))**2/.003))
sweep=np.exp(-((y-.65+.24*(x-.36))**2/.012))
green=72+62*np.sin(6*x+3*y)**2+65*sweep+np.random.default_rng(18).uniform(-48,42,len(tri.simplices))[idx]+32*np.exp(-dist*85)
normal[768:,768:]=[128,128,255]
color[768:,768:]=np.stack([4+174*shine,green+155*shine,10+54*sweep+166*shine],2).clip(0,255)
glow[768:,768:]=(12+shine[:,:,None]*65).astype('uint8')
g=ids[P]==7
b=(V[T[g]][:,:,:2]-[138,-22])/[117,44]
b=(b*236+778)/1024;b[:,:,1]=1-b[:,:,1];uv[g]=b
# Keep the original surface mapping on every unchanged triangle at the fork.
old=np.load(B/'r02/mesh.npz')
def key(t):return tuple(t.round(6).flatten())
lookup={key(t):u for t,u in zip(old['V'][old['T']]*L,old['uv']) if t[:,0].min()>=436}
for i,t in enumerate(V[T]):
 if key(t) in lookup:uv[i]=lookup[key(t)]
metal=np.zeros((1024,1024),np.uint8);rough=np.full((1024,1024),175,np.uint8)
for j,n in enumerate(palette):
 sl=np.s_[j//4*256:j//4*256+256,j%4*256:j%4*256+256]
 metal[sl]=235 if n in ['steel','silver','pearl','wing','forest','pine','jade'] else 0
 rough[sl]=dict(steel=52,silver=46,pearl=42,wing=66,forest=70,pine=70,jade=62,wall=170,gem=64,glint=56,glass=64).get(n,155)
rough[768:,768:]=60
# Preserve round 7 mapping wherever the original triangles survived.
prior=np.load(B/'r07/mesh.npz')
same={key(t):u for t,u in zip(prior['V'][prior['T']]*L,prior['uv'])}
for i,t in enumerate(V[T]):
 if key(t) in same:uv[i]=same[key(t)]
# The unused atlas tile carries the two permanent rear lenses. Radius 6
# is the dark seat, radius 8 the outer edge of the brushed bevel.
sl=np.s_[768:1024,512:768]
u=(x*255-127.5)/14;v=(127.5-y*255)/14;radius=np.hypot(u,v)
def ramp(values):
 return np.interp(radius,[0,1.1,1.9,3.6,5.1,5.7,6.05,6.35,6.65,7.65,8.4],values)
color[sl]=np.stack([ramp(c) for c in [
 [255,246,58,5,1,0,8,23,102,146,80],
 [255,255,255,247,170,58,24,34,115,154,89],
 [249,239,90,29,16,8,19,33,117,159,94]]],2)
# Reflections on curved glass. Keep the emission mask independent.
glass=radius<5.8
sheen=np.exp(-((u+2.5)**2/2.2+(v-2.5+.55*(u+2.5))**2/.42))
bounce=np.exp(-((radius-4.7)/.38)**2)*np.clip(-v/4,0,1)
shade=1-.37*np.clip((v+1)/4,0,1)*np.clip(radius/3,0,1)
paint=color[sl].astype(float)*shade[:,:,None]+sheen[:,:,None]*[120,105,150]+bounce[:,:,None]*[35,100,60]
color[sl][glass]=paint.clip(0,255)[glass]
normal[sl]=[128,128,255]
glow[sl]=ramp([255,255,245,215,170,40,0,0,0,0,0])[:,:,None]
metal[sl]=np.where(radius>6.35,235,0);rough[sl]=np.where(radius>6.35,48,71)
sel=np.array(M)=='lens';a=V[T[sel]]
uv[sel]=np.stack([(640+14*(abs(a[:,:,1])-125))/1024,1-(896-14*(a[:,:,2]-3))/1024],2)
groups=dict(hull=[1,2,3,4,5],glass=[1,6,7],rails=[1,*range(8,13)],wings=[1,13,14,15,20,21],lights=[13,*range(16,20),*range(22,28)],tail=[1,28,29])
for g in (groups if 'parts' in sys.argv else ['r08']):
 out=B/g;out.mkdir(exist_ok=True)
 keep=np.isin(ids,groups.get(g,ids));t=keep[P];v,inv=np.unique(T[t],return_inverse=True)
 np.savez(out/'mesh.npz',V=V[v]/L,T=inv.reshape(-1,3),part=keep.cumsum()[P[t]]-1,map=ids[keep],names=np.array(names)[keep],uv=uv[t])
 for n,a in zip(['color','normal','glow','metal','rough'],[color,normal,glow,metal,rough]):Image.fromarray(a).save(out/('skin-'+n+'.png'))
 (out/'spec.json').write_text(json.dumps(dict(mounts=mounts if g=='r08' else [],fit=DESIGN),indent=2))
