"""Check the saved mesh against the ruler, source drawings and rear inset."""
from shape import *
from collections import Counter
out=B/'r02';m=np.load(out/'mesh.npz')
assert np.allclose(m['V']*L,V) and np.array_equal(m['T'],T)
assert np.allclose(np.ptp(V,0),[556,SPAN,71])
assert len(T)<=4000 and np.isfinite(m['uv']).all() and m['uv'].min()>0 and m['uv'].max()<1
for p in set(P):
 a=V[T[P==p]]
 assert np.linalg.det(a).sum()>0 and np.min(np.linalg.norm(np.cross(a[:,1]-a[:,0],a[:,2]-a[:,0]),axis=1))>1e-7
 edges=Counter((i,j) for t in T[P==p] for i,j in zip(t,np.roll(t,-1)))
 assert all(n==1 and edges[j,i]==1 for (i,j),n in edges.items())
for n in ['color','glow','metal','rough','normal']:assert Image.open(out/('skin-'+n+'.png')).size==(1024,1024)
for x,y,z in mounts:
 assert abs(underside(x,y)-z)<.001
 for dx in [-14,14]:
  for dy in [-10,10]:underside(x+dx,y+dy)
print('Size',np.ptp(V,0),'markers',mounts)
def silhouette(size,xy):
 im=Image.new('1',size);d=ImageDraw.Draw(im)
 for tri in xy[T]:d.polygon(list(map(tuple,tri.round())),1)
 return np.array(im)
def overlap(a,b):return round((a&b).sum()/(a|b).sum(),4)
def overlay(im,p):
 edge=nd.binary_dilation(p,iterations=2)^nd.binary_erosion(p)
 im.paste('#ffb63e',mask=Image.fromarray(edge));return im
im=Image.open(SHEET).convert('RGB')
for n,axes,scale,origin in [('top',[0,1],[1,1/W],[19,632]),('bottom',[0,1],[1,1/W],[1096,632]),('side',[0,2],[554/L,-1],[19,256]),('front',[1,2],[466/SPAN,-466/SPAN],[840,256]),('back',[1,2],[467/SPAN,-467/SPAN],[840,632])]:
 box=CROPS[n];ref=mask(im.crop(box))
 pred=silhouette((box[2]-box[0],box[3]-box[1]),V[:,axes]*scale+origin-box[:2])
 print(n,'full overlap',overlap(ref,pred))
 overlay(im.crop(box),pred).save(out/(n+'-overlay.png'))
art=Image.open(ART).convert('RGB');spec=json.loads((out/'spec.json').read_text())
f=spec['fit'];x,y,z=((V/L-f['at'])@np.array(f['rotation'])).T
xy=np.c_[836-f['f']*x/z,470.5+f['f']*y/z]
print('Hero spike tips',xy[V[:,0]==556])
overlay(art.copy(),silhouette(art.size,xy)).save(out/'design-overlay.jpg',quality=96)
# Actual rear camera. Match wing span and nose on the inset, no independent scaling of parts.
eye=np.array([5.6,0,3.78]);forward=np.array([.57,0,.03])-eye;forward/=np.linalg.norm(forward)
right=np.array([0,1,0]);up=np.cross(right,forward)
def project(v):
 a=v/L-eye;return (a@np.array([right,-up]).T)/(a@forward)[:,None]
land=np.array([[0,0,0],[433,SPAN/2,1],[433,-SPAN/2,1],[556,74.5,5],[556,-74.5,5],[483,0,3]])
q=project(land);scale=500/(q[1,0]-q[2,0])
xy=(project(V)-q[0])*scale+[1363,570]
print('Rear projection',((q-q[0])*scale+[1363,570]).round(1))
overlay(art.copy(),silhouette(art.size,xy)).crop((1090,548,1636,920)).save(out/'rear-overlay.png')
for name,a in [('art',art),('model',Image.open(out/'hero.png'))]:
 a=np.array(a,float);r,g,b=a.transpose(2,0,1)
 for label,k in [('violet',(r>85)&(g<85)&(b>195)),('sapphire',(r<70)&(g<110)&(b>175)),('cyan',(r<85)&(g>180)&(b>220))]:
  print(name,label,np.median(a[k],0))
# Repeat after applying the agreed sheet exceptions, retaining full scores above.
cards=json.loads((HERE/'piece-map.json').read_text())
for n,axes,sc,origin in [('top',[0,1],[1,1/W],[19,632]),('bottom',[0,1],[1,1/W],[1096,632]),('side',[0,2],[554/L,-1],[19,256])]:
 box=CROPS[n];ref=mask(im.crop(box));pred=silhouette((ref.shape[1],ref.shape[0]),V[:,axes]*sc+origin-box[:2])
 valid=np.ones_like(ref)
 for e in cards['exceptions']:
  if e['view']==n:
   x,y,u,v=e['box'];valid[y-box[1]:v-box[1],x-box[0]:u-box[0]]=False
 print(n,'outside approved exceptions',overlap(ref&valid,pred&valid))

# Confirm the light comes through the shell in both views.
assert Image.open(out/'skin-color.png').mode=='RGBA'
for a,b in [('hero','shell'),('concept-rear','without-core')]:
 diff=np.abs(np.asarray(Image.open(out/(a+'.png')),float)-np.asarray(Image.open(out/(b+'.png')),float))
 changed=(diff.max(2)>40).sum()
 assert changed>1000
 print(a,'pixels changed by the inclusion',changed)
# At every internal vertex and triangle centre, a lateral ray must exit the hull once.
outer=V[T[ids[P]==1]];inner=V[T[ids[P]==9]]
for p in np.vstack((inner.reshape(-1,3),inner.mean(1))):
 hits=[]
 for a,b,c in outer:
  mat=np.stack([b-a,c-a,[0,-1,0]],axis=1)
  if abs(np.linalg.det(mat))<1e-10:continue
  u,v,t=np.linalg.solve(mat,p-a)
  if min(u,v,1-u-v)>-1e-7:hits.append(t)
 assert min(hits)<0<max(hits),p
print('Internal prism vertices and face centres enclosed')
