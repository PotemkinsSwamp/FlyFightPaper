"""Check the inherited geometry and light texels in the finished atlas."""
from form import D,w,s,np,Polygon,Point
from PIL import Image
import bake as b
m=np.load(D/'mesh.npz')
def faces(data,key):
 return data['V'][data['T'][data['tags']==key]]
def ordered(t):
 return {tuple(sorted(tuple(np.round(p.astype(float),4)) for p in f)) for f in t}
for name in ['Spirit','Rail1','Rail-1','LipLeft','LipRight']:
 assert ordered(faces(m,name))==ordered(faces(w.prev,name))
def wall(data,key,ring):
 line=Polygon(ring).boundary
 return ordered([f for f in faces(data,key) if all(line.distance(Point(p[:2]))<.0001 for p in f) and Polygon(f[:,:2]).area<.00001])
a=wall(m,'Shroud',s.main);assert a and a==wall(w.prev,'Shroud',s.main)
print('Central tear',len(a),'faces unchanged')
for suffix,sign in [('L',-1),('R',1)]:
 ring=w.rim[:,:2]*[1,sign]
 a=wall(m,'Shroud',ring);assert len(a)==14 and a==wall(w.old,'Wing'+suffix,ring)
 key='WingLight'+suffix
 assert ordered(faces(m,key))==ordered(faces(w.old,key))
 for channel in ['color','glow']:
  path='skin-'+channel+'.png'
  old=np.asarray(Image.open(D.parent/'r01'/path))[::-1];new=np.asarray(Image.open(D/path))[::-1]
  for u,v in zip(w.old['uv'][w.old['tags']==key]*1024,m['uv'][m['tags']==key]*1024):
   delta=v-u;assert np.allclose(delta,np.round(delta[0]),atol=.0001)
   xy,_=b.pixels(u-.5);x,y=xy.T;i,j=(xy+np.round(delta[0]).astype(int)).T
   assert np.array_equal(old[y,x],new[j,i])
 print(suffix,'tear walls, lining, colour and glow match')
print(len(m['V']),'vertices')
from form import last,eye,cheek,perim,LineString
for name in set(last['tags']):
 if name.startswith(('Spar','Fold','Keel','Rail','Spirit','Lip','WingLight')):
  assert ordered(faces(last,name))==ordered(faces(m,name)),name
for ring in [s.main,s.fore,s.mir(s.fore),s.side,s.mir(s.side)]:
 assert wall(m,'Shroud',ring)==wall(last,'Shroud',ring)
assert all(perim.covers(LineString(path)) for path in w.paths)
a=ordered(faces(last,'Shroud'));b4=ordered(faces(m,'Shroud'))
diff=np.array(list(a^b4))
body=diff[(diff[:,:,0].min(1)>190)&(abs(diff[:,:,1]).max(1)<96)]
assert not len(body)
print('Fixed parts, central hood and opening walls match round 3')
p=np.array([(x,y,cheek(x,y)) for x,y in eye])
axis=p[4]-p[0];length=np.linalg.norm(axis);axis/=length
width=np.ptp((p-p[0])@np.cross(axis,np.array([-.39,1.06,1])/np.linalg.norm([-.39,1.06,1])))
print('Eye surface length, width and ratio',length,width,length/width)
