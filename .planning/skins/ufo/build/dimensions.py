"""Dimension the rendered model on the original 478 ruler."""
from review import *
old=np.load(B/'r01/mesh.npz');new=np.load(out/'mesh.npz')
def points(m,i):return m['V'][m['T'][m['map'][m['part']]==i]]*L
for i in range(14,26):
 a,b=points(old,i),points(new,i)
 assert np.allclose(a[:,:,:2],b[:,:,:2])
 if i<20:assert np.allclose(a,b)
for m in [old,new]:
 print('Core width',np.ptp(points(m,1)[:,:,1]))
page=Image.new('RGB',(1740,1130),'#101e2a');d=ImageDraw.Draw(page)
def label(x,y,t,sz=30,c='#f5faff',bold=True):d.text((x,y),t,c,font(sz,bold),anchor='lt')
label(40,38,'UFO   /   Round 2 measurements',43)
label(40,107,'Drawing units. The nose is at 0 and the fork ends at 478.',27,'#bfd3df',False)
page.paste(pic('top').resize((1060,901),Image.Resampling.LANCZOS),(40,175))
for j,(x,y,title,desc) in enumerate([
 (97,10,'Blade nose','The green inlays run from 33 to 161.'),
 (176,-23,'Six-sided silver frame','144 long and 54 across.'),
 (212,6,'Faceted green canopy','117 long, 44 wide. Peak height 42.'),
 (198,39,'Folded shoulders','90 across both shoulders.'),
 (310,0,'Flat deck','Core width fell from 94.3 to 68.'),
 (357,13,'Twin light channels','6 wide between the raised silver edges.'),
 (466,10,'Forked tail','Two slots open through the end.'),
 (389,207,'Wing span','415.7 across. See the review page for depth.')],1):
 u=570+(x-239)*1060/(478*1.12);v=625-y*1060/(478*1.12)
 dx,dy=[(-30,87),(-55,112),(0,-115),(-80,-108),(0,111),(0,-95),(-12,-94),(-75,52)][j-1]
 d.line((u,v,u+dx,v+dy),'#152639',4);d.ellipse((u-5,v-5,u+5,v+5),'white','#152639',2)
 u+=dx;v+=dy;d.ellipse((u-19,v-19,u+19,v+19),'#152639','white',2)
 d.text((u,v),str(j),'white',font(21,True),anchor='mm')
 h=194+(j-1)*109;label(1130,h,str(j)+'    '+title,29,'#8ae8c3');label(1130,h+44,desc,22,'white',False)
page.save(out/'measurements.jpg',quality=96)
