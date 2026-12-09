"""Shared indigo paper artwork. Coordinates below are in the 512 square atlas."""
from PIL import Image,ImageDraw,ImageFilter
import numpy as np,json
from pathlib import Path
D=Path(__file__).resolve().parent
S=4
im=Image.new('RGB',(512*S,512*S),(30,44,112));gl=Image.new('L',im.size)
edge=(226,240,255)
def pts(p):return [(round(x*S),round(y*S)) for x,y in p]
def line(img,p,c,w):ImageDraw.Draw(img).line(pts(p),fill=c,width=round(w*S),joint='curve')
def poly(p,c):ImageDraw.Draw(im).polygon(pts(p),fill=c)
def dot(img,x,y,r,c):ImageDraw.Draw(img).ellipse(pts([(x-r,y-r),(x+r,y+r)]),fill=c)
# Paired rounded lobes with a cut into the outer edge.
half=[(.065,.07),(.32,.44),(.415,.62),(.426,.76),(.38,.88),(.29,.96),(.145,1),(.092,.985)]
outline=half+[(0,.865)]+[(-x,y) for x,y in half[::-1]]
def fan(p,mid,colors,w):
 for i,a in enumerate(p):poly([mid,a,p[(i+1)%len(p)]],colors[i%len(colors)])
 line(im,p+[p[0]],edge,w)
for x,back in [(115,False),(349,True)]:
 p=[(x+220*a,244-224*r) for a,r in outline];mid=(x,145)
 colors=[(45,68,155),(52,77,165),(58,82,167),(64,88,175),(67,91,177),(70,94,174),(59,78,153),(47,64,140),(35,51,126),(42,57,132),(45,61,138),(45,65,145),(40,60,137),(37,56,133),(34,51,125),(31,49,119),(28,42,106)]
 if back:colors=[tuple(int(v*.86) for v in c) for c in colors[::-1]]
 fan(p,mid,colors,4.2)
 line(im,[(x,226),mid,(x,50)],(134,158,221),1.35)
 if not back:
  for dx,h in [(-13,54),(1,72),(16,46)]:
   path=[(x,236),(x+dx*.4,217),(x+dx,244-h)]
   for a,c,w in [(im,(255,183,74),3),(gl,220,3)]:
    line(a,path,c,w);dot(a,x+dx,244-h,4,c)
  dot(im,x,225,9,(255,251,218));dot(gl,x,225,9,255)
# Pointed reverse folds, stem strips, mounting tab and centre.
fan([(77,486),(18,415),(77,274),(136,415)],(77,403),[(25,41,111),(61,83,168),(36,52,131),(23,38,102)],4)
line(im,[(77,482),(77,279)],edge,3)
for x,w,h in [(165,57,211),(244,94,94),(244,94,76)]:
 y=392 if h==76 else 271
 p=[(x,y),(x+w,y),(x+w,y+h),(x,y+h)]
 poly(p,(40,55,132));poly([p[0],p[1],p[2]],(59,80,161));line(im,p+[p[0]],edge,3)
dot(im,415,353,57,(255,186,78));dot(im,415,353,33,(255,255,236));dot(gl,415,353,57,255)
# Small matte navy swatch for concealed paper returns.
poly([(377,435),(478,435),(478,493),(377,493)],(29,42,103))
line(im,[(486,264),(486,490)],edge,1.5)
for name,a in [('color',im),('glow',gl)]:a.resize((512,512),Image.Resampling.LANCZOS).save(D/(name+'.png'))
(D/'petal.json').write_text(json.dumps(outline))
