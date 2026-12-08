from shape import *
from PIL import ImageFont
sys.path.insert(0,str(ROOT/'.claude/skills/concept-to-blender'))
import sheet_tools as st
out=B/'r05'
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
