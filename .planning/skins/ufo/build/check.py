from shape import *
from PIL import ImageFont
sys.path.insert(0,str(ROOT/'.claude/skills/concept-to-blender'))
import sheet_tools as st
out=B/'r08'
mesh=np.load(out/'mesh.npz')
assert np.allclose(mesh['V']*L,V) and np.array_equal(mesh['T'],T)
a=V[T];assert np.min(np.linalg.norm(np.cross(a[:,1]-a[:,0],a[:,2]-a[:,0]),axis=1))>1e-7
connected={0}
while True:
 old=len(connected)
 for i in set(P)-connected:
  for j in connected:
   b,c=T[P==i],T[P==j]
   if st._inside(V[np.unique(b)],V,c).any() or st._inside(V[np.unique(c)],V,b).any():
    connected.add(i);break
 if old==len(connected):break
print('Disconnected',set(P)-connected)
print('Size',np.ptp(V,0),'markers',mounts)
def section_points(d):
 t=a[(ids[P]>=13)&(ids[P]<=25)]
 result=[]
 for b,c in zip(t.transpose(1,0,2),np.roll(t,1,axis=1).transpose(1,0,2)):
  k=(b[:,1]<=d)&(c[:,1]>d)|(c[:,1]<=d)&(b[:,1]>d)
  u,v=b[k],c[k];result.extend(u+(v-u)*((d-u[:,1])/(v[:,1]-u[:,1]))[:,None])
 return np.array(result)
for d in [47,55,112,175,193,202]:
 v=section_points(d);print(d,'depth',round(np.ptp(v[:,2]),2),'target',sample(SPAN_PROFILE,d),'peak',round((v[v[:,2].argmax(),0]-limits(d)[0])/np.ptp(limits(d)),3))
im=Image.open(SHEET).convert('RGB')
for n,axes,scale,org in [('top',[0,1],[1,1/W],[50,637]),('bottom',[0,1],[1,1/W],[1112,637]),('side',[0,2],[526/L,-1],[26,263]),('back',[1,2],[1/H,-1],[838,640]),('front',[1,2],[1/H,-1],[838,263])]:
 box=CROPS[n];ref=mask(im.crop(box));m=Image.new('1',im.size);draw=ImageDraw.Draw(m)
 for tri in a[:,:,axes]*scale+org:draw.polygon(list(map(tuple,tri.round())),1)
 pred=np.asarray(m.crop(box));score=(pred&ref).sum()/(pred|ref).sum()
 print(n,'IoU',round(score,4))
 rgb=np.zeros((*pred.shape,3),np.uint8);rgb[:]=[22,29,42];rgb[ref]=[248,165,66];rgb[pred]=[32,197,193];rgb[pred&ref]=[227,232,238]
 Image.fromarray(rgb).save(out/(n+'-overlay.png'))
for f in [ART,out/'hero.png']:
 a1=np.asarray(Image.open(f).convert('RGB'),float);r,g,b=a1.transpose(2,0,1)
 for n,k in [('silver',(abs(r-g)<12)&(abs(g-b)<25)&(r>110)&(r<245)),('green',(g>30)&(g<145)&(r<25)&(b>g*.35)&(b<g*.86)),('light',(g>245)&(r>230)&(b>228)),('glass',(g>30)&(r<30)&(b<g*.35))]:
  print(f.name,n,np.median(a1[k],0))

# Guard the approved round 7 geometry and finish. Only the rear wall,
# the return immediately ahead of it and the old top openings may change.
assert len(connected)==len(names) and len(T)<=4000
old=np.load(B/'r07/mesh.npz')
for i in set(ids)-{13}:
 k=ids[P]==i;j=old['map'][old['part']]==i
 assert np.array_equal(mesh['V'][T[k]],old['V'][old['T'][j]])
 assert np.array_equal(mesh['uv'][k],old['uv'][j])
assert json.loads((out/'spec.json').read_text())['mounts']==json.loads((B/'r07/spec.json').read_text())['mounts']
for n in ['color','normal','glow','metal','rough']:
 f='skin-'+n+'.png'
 oldmap=np.array(Image.open(B/'r07'/f));now=np.array(Image.open(out/f))
 assert now.shape[:2]==(1024,1024)
 oldmap[768:,512:768]=now[768:,512:768]
 assert np.array_equal(oldmap,now)
# Rear-facing triangles must not fold over. Check the lens depth against
# the local plane of the ring, including both mirrored wings.
t=V[T[np.array(M)=='lens']]
assert np.all(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])[:,0]>0)
for sign in [-1,1]:
 v=np.unique(t[t[:,0,1]*sign>0].reshape(-1,3),axis=0)
 d=sign*v[:,1];r=np.hypot(d-125,v[:,2]-3)
 depth=limits(112)[1]+(d-112)*(limits(132)[1]-limits(112)[1])/20-v[:,0]
 assert np.isclose(r.max(),8) and np.isclose(depth.min(),0) and np.isclose(depth.max(),2.35)
 assert np.allclose(depth[r<.01],0) and np.allclose(depth[np.isclose(r,6)],2.35)
 print('Rear light',sign*125,'flush, diameter 16, glass 12, seat depth 2.35')
