"""UFO measurements only. Run from the repository root with python -B.
X runs back from the nose. D is distance from the centre. Z is up from
the nose point. Keep source pixels distinct from normalized dimensions.
"""
from pathlib import Path
import json,sys
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as nd
from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation
from scipy.interpolate import PchipInterpolator
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
SKINS=HERE.parents[1]
sys.path.insert(0,str(SKINS))
from outline_tools import area
SHEET=SKINS/'model-sheets/mythical/ufo/ufo-sheet.png'
ART=SKINS/'next-round/short-fins/ufo/ufo.png'
CROPS=dict(top=[35,430,550,839],side=[10,170,580,330],front=[603,180,1070,315],
 back=[600,561,1070,712],bottom=[1100,430,1610,840],three_quarter=[1090,54,1664,402])
L=478.;SPAN=L/1.15;W=SPAN/388;H=SPAN/433
# Curved outline traced clockwise, root sunk under body. Source X,D, not absolute pixels.
OUT=[(177,34),(181,44),(187,60),(196,80),(208,100),(223,120),(241,140),
 (253,150),(267,160),(284,170),(306,180),(321,185),(337,189),(355,192),
 (373,193.5),(389,194),(404,193.5),(417,192),(410,189),(402,185),(394,180),
 (382,170),(372,160),(361,140),(354,120),(352,100),(353,80),(357,60),(362,44),(366,34)]
# D, fine line, silver leading edge, crease, trailing edge. Last three converge.
BAND=[(34,232,261,313,316),(44,234,262,314,316),(60,237,264,313,315),
 (80,245,271,316,322),(100,256,280,322,335),(120,270,293,329,354),
 (140,289,312,340,360),(150,302,324,348,365),(160,316,337,356,372),
 (170,333,354,368,381),(180,353,376,386,393),(185,369,388,397,401),
 (190,393,404,408,410),(192,417,417,417,417)]
# Each light follows the arc. Endpoints read on the upper half, mirrored below.
LAMPS=[((224,80),(237,103),5.5),((256,128),(274,145),5),
       ((298,159),(317,170),4.5),((342,180),(361,185),3.5)]
# Hull half-width from above, independent of the canopy bezel.
WIDTH=[(0,0),(40,9),(80,17),(120,25),(160,34),(200,44),(240,42),(300,39),
 (360,37),(410,35),(446,31),(460,26),(478,14)]
# Raw side roof and lower hull, wing occlusion interpolated after x170.
ROOF=[(0,0),(40,8),(80,16),(120,24),(160,31),(200,33),(245,33),
 (278,34),(320,33),(385,32),(430,30),(455,26),(478,23)]
KEEL=[(0,0),(40,-4),(80,-9),(120,-13),(160,-17),(200,-19),(245,-18),
 (300,-15),(375,-10),(430,-7),(455,-4),(478,0)]
# Wing maximum section envelope from the front. Z zero is the pointed nose in
# side view, aligned by canopy apex. Front and back agree to roughly one pixel.
SECTION=[(43,31,-23),(50,30,-23),(75,29,-22),(100,27,-21),(125,25,-18),
 (145,23,-15),(160,22,-12),(175,20,-8),(185,20,-5),(195,19,-1),
 (205,18,5),(212,17,10),(216.5,16,16)]
# Top plan outlines. Each list is a closed outline unless noted.
GLASS=[(149,0),(166,12),(191,22),(210,26),(222,25),(242,17),(269,0),
       (243,-17),(222,-25),(205,-26),(185,-21),(165,-12)]
RIM=[(124,0),(156,18),(184,30),(212,36),(230,33),(251,23),(279,0),
     (251,-23),(230,-33),(212,-36),(184,-30),(156,-18)]
NOSE=[(44,5),(154,17),(133,5)]
SPINE=[(266,0),(275,4),(410,4),(424,0),(410,-4),(275,-4)]
CHANNEL=[(242,24),(259,17),(362,17),(362,24)]
TIP=[(404,24),(421,16),(471,16),(449,23),(433,25)]
BELLY=[(0,0),(133,10),(247,10),(284,26),(358,21),(449,18),(478,14),
       (478,-14),(449,-18),(358,-21),(284,-26),(247,-10),(133,-10)]
# Canopy rises from its collar. Side drawing gives apex at x229, 51 above nose.
DOME=[(149,32),(170,40),(192,46),(211,50),(225,51),(241,48),(258,41),(269,35)]
SOCKETS=[82,132]  # proposed lateral centres on the finished 416-wide span
def sample(rows,x,col=1):
 return PchipInterpolator(np.array(rows)[:,0],np.array(rows)[:,col])(x).tolist()
# Alan's correction. SECTION above is the original drawing only. These are
# proposed finished envelopes INCLUDING the silver plates. Never stack the
# whole plate thickness on top of this profile. Sink the roots and feather tips.
# Distance out, maximum depth, centre height. Dimensions use the 478 ruler.
SPAN_PROFILE=[(34,32,4),(47,32,4),(55,31,4),(82,28,4),(112,24,5),
              (132,21,6),(155,17,8),(175,12,10),(193,7,12),(202,4,14),(SPAN/2,0,15)]
# Fraction back from the curved front, fraction of local maximum thickness.
CHORD_PROFILE=[(0,.035),(.03,.075),(.10,.17),(.25,.40),(.50,.77),
               (.64,.94),(.73,1),(.82,.975),(.90,.85),(.96,.59),(.99,.32),(1,.045)]
CUTS=[('A',55),('B',112),('C',175)]
RIM_DIAMETER=17
OPENING=14
def limits(d):
 o=d/W
 # The final few units turn inward again. Split at the widest point.
 return tuple(sample([(y,x) for x,y in side],o) for side in (OUT[:16],OUT[15:][::-1]))
def section(d,t):
 z=sample(SPAN_PROFILE,d,2)
 half=sample(SPAN_PROFILE,d)*np.asarray(sample(CHORD_PROFILE,t))/2
 return z+half,z-half
def socket(d):
 # Front elevation only. A small local fairing is required at the thin lip.
 return [round(limits(d)[0],2),d,round(sample(SPAN_PROFILE,d,2),2),round(sample(SPAN_PROFILE,d),2)]
def fit(obs):
 # Pirate-style perspective fit, with centre fixed and soft loss for distorted tips.
 xyz=np.array([[0,0,0],[417,192*W,15],[417,-192*W,15],[478,0,12],
               [149,0,32],[220,0,51],[269,0,35]])/L
 def cam(p):
  a,b,c,dist,f,dx,dy=p
  R=Rotation.from_euler('ZXY',[a,b,c]).as_matrix()
  return R,np.array([.5,0,.04])+R@[dx,dy,dist],f
 def err(p):
  R,C,f=cam(p);x,y,z=((xyz-C)@R).T
  return (np.c_[836-f*x/z,470.5+f*y/z]-obs).ravel()
 p=least_squares(err,[-.9,1.1,0,4,6000,0,0],bounds=([-1.6,.45,-.35,1,500,-2,-2],[-.1,1.55,.35,40,80000,2,2]),loss='soft_l1',f_scale=16,x_scale='jac').x
 R,C,f=cam(p)
 return dict(rotation=R.tolist(),at=C.tolist(),f=f,landmarks=obs,error=err(p).reshape(-1,2).round(1).tolist())
DESIGN=fit([[201,834],[491,60],[1599,469],[1199,224],[520,539],[660,393],[791,406]])
ANGLE=fit([[1115,378],[1297,76],[1649,265],[1558,151],[1248,278],[1309,222],[1364,223]])
def mask(im):
 a=np.asarray(im,float);bg=np.median(a[:6,:6],axis=(0,1))
 return nd.binary_fill_holes(np.linalg.norm(a-bg,axis=2)>110)
def trace():
 im=Image.open(SHEET).convert('RGB');d=ImageDraw.Draw(im)
 for v,box in CROPS.items():
  m=mask(im.crop(box));y,x=np.where(m);print(v,x.min()+box[0],y.min()+box[1],np.ptp(x)+1,np.ptp(y)+1)
 def line(p,c='yellow',closed=False):
  d.line([(round(x),round(y)) for x,y in p+p[:int(closed)]],c,1)
 for k in (-1,1):
  for base in (50,1112):
   T=lambda x,y:(base+x,637+k*y)
   line([T(*p) for p in OUT],closed=True)
   for j in range(1,5):line([T(row[j],row[0]) for row in BAND],['white','orange','cyan','orange'][j-1])
   for a,b,_ in LAMPS:line([T(*a),T(*b)],'red')
   line([T(*p) for p in WIDTH])
  for p in [NOSE,CHANNEL,TIP]:line([(50+x,637+k*y) for x,y in p],'cyan',True)
  for j in [1,2]:
   for dy in [0,377]:line([(838+k*r[0],263-r[j]+dy) for r in SECTION])
 for p in [GLASS,RIM,SPINE]:line([(50+x,637+y) for x,y in p],'cyan',True)
 line([(1112+x,637+y) for x,y in BELLY],'cyan',True)
 for p,c in [(ROOF,'yellow'),(KEEL,'orange'),(DOME,'cyan')]:
  line([(26+x*526/478,263-z*526/478) for x,z in p],c)
 im.save(HERE/'pieces-check.png')
 print('wing area',abs(area(OUT)),'sockets',list(map(socket,SOCKETS)))
 print('art residual',DESIGN['error'],'sheet residual',ANGLE['error'])
if __name__=='__main__':trace()
