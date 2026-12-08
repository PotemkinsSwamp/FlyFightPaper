"""Dimension the rendered model on the original 478 ruler."""
from review import *
old=np.load(B/'r02/mesh.npz');new=np.load(out/'mesh.npz')
def points(m,i):return m['V'][m['T'][m['map'][m['part']]==i]]*L
for i in range(13,26):
 assert np.array_equal(points(old,i),points(new,i))
def fork(m):
 t=m['V'][m['T']]*L
 return {tuple(a.round(6).flatten()):u for a,u in zip(t,m['uv']) if a[:,0].min()>=437.99999}
a,b=fork(old),fork(new)
print('Fork triangles',len(a),len(b),'missing',len(a.keys()-b.keys()),'extra',len(b.keys()-a.keys()))
assert a.keys()==b.keys() and all(np.array_equal(a[k],b[k]) for k in a)
for m in [old,new]:
 print('Core width',np.ptp(points(m,1)[:,:,1]))
page=Image.new('RGB',(1740,1130),'#101e2a');d=ImageDraw.Draw(page)
def label(x,y,t,sz=30,c='#f5faff',bold=True):d.text((x,y),t,c,font(sz,bold),anchor='lt')
label(40,38,'UFO   /   Round 4 measurements',43)
label(40,107,'Drawing units. The nose is at 0 and the fork ends at 478.',27,'#bfd3df',False)
page.paste(pic('top').resize((1060,901),Image.Resampling.LANCZOS),(40,175))
for j,(x,y,title,desc) in enumerate([
 (97,10,'Blade nose','The green inlays run from 35 to 165.'),
 (176,-23,'Six-sided silver frame','160 long and 61 across.'),
 (212,6,'Faceted green canopy','140 long, 52.8 wide. Peak height 52.5.'),
 (198,39,'Folded shoulders','102 across both shoulders.'),
 (355,18,'Angled plate joint','Centred at 355 on the 478 ruler.'),
 (310,19,'Long recessed leaves','Each opening runs from 240 to 344.'),
 (413,15,'Short recessed leaves','From 397 to 464, into the original fork.'),
 (389,207,'Wing span','415.7 across. See the review page for depth.')],1):
 u=570+(x-239)*1060/(478*1.12);v=625-y*1060/(478*1.12)
 dx,dy=[(-30,87),(-55,112),(0,-115),(-80,-108),(0,111),(0,-95),(-12,-94),(-75,52)][j-1]
 d.line((u,v,u+dx,v+dy),'#152639',4);d.ellipse((u-5,v-5,u+5,v+5),'white','#152639',2)
 u+=dx;v+=dy;d.ellipse((u-19,v-19,u+19,v+19),'#152639','white',2)
 d.text((u,v),str(j),'white',font(21,True),anchor='mm')
 h=194+(j-1)*109;label(1130,h,str(j)+'    '+title,29,'#8ae8c3');label(1130,h+44,desc,22,'white',False)
page.save(out/'measurements.jpg',quality=96)
