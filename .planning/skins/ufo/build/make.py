from shape import *
palette=dict(steel='89899a',silver='c8c8d5',pearl='dedee9',wall='231f2c',forest='00402d',wing='006039',jade='00a451',light='11ee66',lime='baff77',white='fafffa',gem='00751b',glint='00b632',pine='00391c',glass='006515',flash='42ff96')
rng=np.random.default_rng(41)
color=np.zeros((1024,1024,3),np.uint8);glow=np.zeros_like(color);normal=np.zeros_like(color)
y,x=np.mgrid[:256,:256]/255
uv=np.empty((len(T),3,2))
for j,(n,c) in enumerate(palette.items()):
 r=j//4*256;q=j%4*256;sl=np.s_[r:r+256,q:q+256]
 grain=nd.gaussian_filter(rng.normal(size=x.shape),.55)
 fold=np.sin(8*x+4*y)*.042+.035*np.cos(17*y-10*x)+.022*grain
 edge=np.minimum.reduce([x,y,1-x,1-y])
 value=1+fold-.16*np.exp(-edge*22)
 rgb=np.array(list(bytes.fromhex(c)))*value[:,:,None]
 if n=='white':
  t=np.clip((edge-.026)*12,0,1)[:,:,None];rgb=rgb*t+[0,255,45]*(1-t)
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
 normal[sl]=np.stack([128-40*gx,128+40*gy,x*0+255],2)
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
groups=dict(hull=[1,2,3,4,5],glass=[1,6,7],rails=[1,*range(8,13)],wings=[1,13,14,15,20,21],lights=[13,*range(16,20),*range(22,28)],tail=[1,28,29])
for g in (groups if 'parts' in sys.argv else ['r01']):
 out=B/g;out.mkdir(exist_ok=True)
 keep=np.isin(ids,groups.get(g,ids));t=keep[P];v,inv=np.unique(T[t],return_inverse=True)
 np.savez(out/'mesh.npz',V=V[v]/L,T=inv.reshape(-1,3),part=keep.cumsum()[P[t]]-1,map=ids[keep],names=np.array(names)[keep],uv=uv[t])
 for n,a in zip(['color','normal','glow'],[color,normal,glow]):Image.fromarray(a).save(out/('skin-'+n+'.png'))
 (out/'spec.json').write_text(json.dumps(dict(mounts=mounts if g=='r01' else [],fit=DESIGN),indent=2))
