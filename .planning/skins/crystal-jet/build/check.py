"""Check the saved mesh against the ruler, source drawings and rear inset."""
from shape import *
from collections import Counter
out=B/'r08';m=np.load(out/'mesh.npz')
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
art=Image.open(B.parent/'edge/d/concept-d.png').convert('RGB');spec=json.loads((out/'spec.json').read_text())
f=spec['fit'];x,y,z=((V/L-f['at'])@np.array(f['rotation'])).T
xy=np.c_[836-.94*f['f']*x/z,470.5+.94*f['f']*y/z]
print('Hero spike tips',xy[V[:,0]==502])
overlay(art.copy(),silhouette(art.size,xy)).save(out/'design-overlay.jpg',quality=96)
# Actual rear camera. Match wing span and nose on the inset, no independent scaling of parts.
eye=np.array([5.6,0,2.94]);forward=np.array([.57,0,.03])-eye;forward/=np.linalg.norm(forward)
right=np.array([0,1,0]);up=np.cross(right,forward)
def project(v):
 a=v/L-eye;return (a@np.array([right,-up]).T)/(a@forward)[:,None]
land=np.array([[-54,0,0],[433,SPAN/2,1],[433,-SPAN/2,1],[502,66,1.5],[502,-66,1.5],[483,0,3]])
q=project(land);scale=1784/(q[1,0]-q[2,0])
xy=(project(V)-q[0])*scale+[940,69]
print('Rear projection',((q-q[0])*scale+[940,69]).round(1))
overlay(Image.open(B.parent/'edge/d/rear-rules.png').convert('RGB'),silhouette((1950,1140),xy)).save(out/'rear-overlay.png')
# Compare the dominant connected drawing silhouette to the mesh in the same frame.
# The drawn underwing accessories remain in this conservative comparison.
ref=np.asarray(Image.open(B.parent/'edge/d/rear-rules.png').convert('RGB'),float)
bg=np.median(ref[:50,:200],axis=(0,1))
labels,count=nd.label(np.linalg.norm(ref-bg,axis=2)>48)
target=nd.binary_fill_holes(labels==np.argmax(np.bincount(labels.ravel())[1:])+1)
print('Chosen rear overlap including drawn accessories',overlap(target,silhouette((1950,1140),xy)))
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


assert Image.open(out/'skin-color.png').mode=='RGB'
assert mounts==json.loads((B/'r03/spec.json').read_text())['mounts']
old=np.load(B/'r06/mesh.npz')
for i in [7]:
 def tris(data):return data['V'][data['T'][data['map'][data['part']]==i]]
 assert np.array_equal(tris(old),tris(m))
def key(t):return tuple(sorted(tuple(q) for q in t.round(7)))
faces={key(t) for t in V[T]}
assert all(key(t*[1,-1,1]) in faces for t in V[T])
assert len(floaters)==6 and all(z==1 for x,y,z in floaters)
assert sum(ids==2)==32 and sum(ids==9)==6
assert sorted(sum(objects.values(),[]))==sorted(set(ids))
for name,parts in objects.items():
 sel=np.isin(ids[P],parts)
 print(name,sel.sum(),np.ptp(V[T[sel]].reshape(-1,3),0))
glow=np.asarray(Image.open(out/'skin-glow.png'))
x,y=(m['uv'][ids[P]==8].mean(1)*1024).astype(int).T
assert glow[1023-y,x].min()==255
# The shortened blades and the nose extension preserve the original overall box.
assert np.allclose([V[:,0].min(),V[:,0].max()],[-54,502])
assert np.allclose((project(land[3:5])-q[0])[:,1]*scale+69,1025,atol=1)
assert V[T[ids[P]==2],2].max()<30<V[:,2].max()
original=json.loads((B/'r06/spec.json').read_text())
assert spec['mounts']==original['mounts'] and spec['floaters']==original['floaters']
assert np.std(np.asarray(Image.open(out/'skin-normal.png'))[:,:,0])>1

# Paint-only lock. Check every geometry array, atlas coordinate and non-colour map.
previous=B/'r07'
with np.load(previous/'mesh.npz') as locked:
 assert all(np.array_equal(m[k],locked[k]) for k in locked.files)
assert spec==json.loads((previous/'spec.json').read_text())
for channel in ['normal','metal','rough']:
 file='skin-'+channel+'.png'
 assert np.array_equal(Image.open(previous/file),Image.open(out/file))
from brightness import measure,sources
values=np.stack([measure(f) for f in sources])
print('Rear measurements',values.round(2))
assert np.all(abs(values[2]/values[0]-1)<.10)
assert np.all(abs(values[2]/[102,35,195,7]-1)<.10)
