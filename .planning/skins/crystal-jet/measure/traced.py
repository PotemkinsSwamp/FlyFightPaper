"""Crystal Jet drawing survey. No model geometry. X aft, Y across, Z up."""
from pathlib import Path
import json,sys
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy.spatial.transform import Rotation
from scipy.optimize import least_squares
from scipy import ndimage as nd
HERE=Path(__file__).resolve().parent
SK=HERE.parents[1];ROOT=SK.parents[1]
ART=SK/'next-round/short-fins/crystal-jet/crystal-jet.png'
SHEET=SK/'model-sheets/mythical/crystal-jet/crystal-jet-sheet.png'
CROPS=dict(top=[5,420,590,834],side=[5,182,590,292],front=[590,180,1090,300],back=[590,556,1090,676],bottom=[1088,420,1668,834],three_quarter=[1110,84,1667,374])
L=556.;SPAN=L/1.15;W=SPAN/388
# Original pixel traces, relative to top nose (19,632). Upper and lower halves averaged.
HALF=[(0,0),(106,18),(130,23),(211,43),(433,194),(389,50),(556,30),(439,18),(485,0)]
SIDE=[(0,0),(190,32),(232,46),(260,48),(283,46),(313,54),(359,47),(399,55),(512,47),(444,36),(461,31),(554,23),(449,11),(430,3),(495,-3),(318,-16),(198,-17)]
# Proposed section stations. Width is half width in finished units. Roof excludes raised stones.
BODY=[(0,0,0,0),(106,22,18,-9),(165,36,29,-14),(205,49,34,-17),(260,50,32,-17),(330,47,30,-16),(390,40,27,-12),(453,29,23,-10),(482,26,22,-10)]
WING=[(196,36),(433,SPAN/2),(386,45),(340,37)]
# At station 211 the diamond wing is 27 deep at root, 14 halfway out, zero at the sharp point.
# Split each broad face into fans around the shoulder, midpoint and purple outer bevel.
FACETS=[(211,53),(256,58),(304,104),(373,187),(433,SPAN/2),(388,61),(315,53)]
# x, half breadth, highest ridge, buried base. Three successive V faces, final stone ends above outlet.
BACK=[[(185,1,32,26),(230,21,46,27),(256,19,40,26),(293,0,31,27)],
 [(242,1,37,27),(285,22,52,26),(311,20,45,25),(350,0,30,24)],
 [(299,1,37,24),(339,25,54,24),(389,24,46,21),(438,16,36,17),(470,0,25,16)]]
# x, centre distance, half width, ridge, bottom. Tips are spread to match the rear inset.
SPIKE=[(324,36,3,17,4),(385,46,16,34,-3),(416,52,14,29,-2),(556,74.5,0,5,5)]
# Centre at z=3, outer octagon spans 52 by 40, inner blue aperture 34 by 28, seated 3 forward.
OUTLET=[(453,25,19),(474,26,20),(485,26,20),(485,17,14),(482,17,14)]
def mask(im):
 a=np.asarray(im.convert('RGB'),float)
 return nd.binary_fill_holes(np.linalg.norm(a-[255,0,255],axis=2)>90)
def fit(obs,init,spread=74.5):
 xyz=np.array([[0,0,0],[433,SPAN/2,0],[433,-SPAN/2,0],[556,spread,5],[556,-spread,5],[485,0,3]],float)/L
 def unpack(p):
  a,b,c,d,f,dx,dy=p
  R=Rotation.from_euler('ZXY',[a,b,c]).as_matrix()
  return R,np.array([.5,0,.02])+R@[dx,dy,d],f
 def project(p):
  R,C,f=unpack(p);x,y,z=((xyz-C)@R).T
  return np.c_[836-f*x/z,470.5+f*y/z]
 p=least_squares(lambda p:(project(p)-obs).ravel(),[*init,7,8000,0,0],bounds=([-7,.1,-1,1,200,-3,-3],[7,1.65,1,50,120000,3,3]),x_scale='jac',loss='linear',f_scale=15).x
 R,C,f=unpack(p)
 return dict(rotation=R.tolist(),at=C.tolist(),f=f,landmarks=obs,projected=project(p).round(1).tolist(),error=(project(p)-obs).round(1).tolist())
hero=[[182,770],[253,228],[1547,520],[1165,146],[1236,230],[1100,234]]
rear=[[1363,570],[1113,816],[1613,816],[1285,897],[1440,897],[1363,842]]
angle=[[1123,362],[1184,136],[1652,259],[1580,105],[1607,136],[1531,145]]
# In the rear camera the positive wing is on the right.
rear[1],rear[2]=rear[2],rear[1];rear[3],rear[4]=rear[4],rear[3]
fits=dict(design=fit(hero,[-.9,1.1,0]),rear=fit(rear,[np.pi/2,1.,0]),sheet=fit(angle,[-.9,1.1,0],37))
def survey():
 im=Image.open(SHEET).convert('RGB');draw=ImageDraw.Draw(im)
 for name,box in CROPS.items():
  m=mask(im.crop(box));y,x=np.where(m);print(name,'bounds',box[0]+x.min(),box[1]+y.min(),np.ptp(x)+1,np.ptp(y)+1)
 for ox,name in [(19,'top'),(1096,'bottom')]:
  pts=[(ox+x,632+y) for x,y in HALF+[(x,-y) for x,y in HALF[-2:0:-1]]]
  p=Image.new('1',im.size);ImageDraw.Draw(p).polygon(pts,1)
  a=mask(im.crop(CROPS[name]));b=np.array(p.crop(CROPS[name]));print(name,'raw outline overlap',round((a&b).sum()/(a|b).sum(),4))
  draw.line(pts+pts[:1],'yellow',1)
 pts=[(19+x,256-z) for x,z in SIDE];draw.line(pts+pts[:1],'yellow',1)
 for k,v in fits.items():print(k,v['error'])
 im.save(HERE/'trace-check.png')
if __name__=='__main__':survey()
