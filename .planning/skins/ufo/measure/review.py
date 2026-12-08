"""Annotated design and two scaled elevation sketches. No 3D geometry."""
from traced import *
from PIL import ImageFont
ink='#11283b';grey='#395368';white='#ffffff';green='#00613e';dark='#18252b';silver='#c8cbd7';lit='#43fe76'
page=Image.new('RGB',(3344,2920),'#f6f9fb')
page.paste(Image.open(ART).resize((3344,1882),Image.Resampling.LANCZOS))
d=ImageDraw.Draw(page)
def pt(p):return tuple(round(x*2) for x in p)
def box(a,b,c,e):return (*pt((a,b)),*pt((c,e)))
def text(x,y,msg,n=26,c=ink,bold=False,tag=False):
 f=ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib' if bold else 'segoeui')+'.ttf',2*n)
 l,t,r,b=d.textbbox((0,0),msg,font=f)
 if tag:
  w=(r-l)/4+20;h=(b-t)/4+15
  d.rounded_rectangle(box(x-w,y-h,x+w,y+h),24,fill=white)
 d.text((2*x-(r+l)/2,2*y-(b+t)/2),msg,font=f,fill=c)
def line(points,c=ink,w=2):d.line([pt(p) for p in points],fill=c,width=2*w,joint='curve')
def arrow(a,b):
 v=np.subtract(b,a);v=v/np.linalg.norm(v);q=np.array(b)-28*v;w=13*np.array([-v[1],v[0]])
 for c,t in [(white,10),(ink,5)]:
  line([a,q],c,t);line([q+w,b,q-w,q+w],c,t)
  d.polygon([pt(q+w),pt(b),pt(q-w)],fill=c)
arrow((1000,98),(1195,221));text(958,75,'One round outlet?',33,ink,True,True)
arrow((224,191),(408,226));text(221,169,'Four lights per wing face',30,ink,True,True)
arrow((1121,660),(1087,601));text(1110,691,'Recess the domes here',31,ink,True,True)
arrow((324,591),(621,495));text(188,601,'Raised green glass',30,ink,True,True)
text(836,987,'Proposed shape     /     478 long     /     416 across     /     cockpit length 120',30,ink,True)
line([(48,1029),(1624,1029)],'#ced9e2',1)
line([(836,1053),(836,1420)],'#ced9e2',1)
def elevation(cx,front):
 cy=1224;scale=1.75
 def xy(o,z):return (cx+o*scale,cy-z*scale)
 def poly(points,c):d.polygon([pt(xy(*p)) for p in points],fill=c)
 def circle(o,z,r,c):
  x,y=xy(o,z);t=r*scale;d.ellipse(box(x-t,y-t,x+t,y+t),fill=c)
 def strip(v1,v2,c):
  poly(v1+v2[::-1],c)
 for k in [-1,1]:
  offsets=[k*H*r[0] for r in SECTION];offsets[0]=k*34
  top=[(o,H*r[1]) for o,r in zip(offsets,SECTION)]
  bot=[(o,H*r[2]) for o,r in zip(offsets,SECTION)]
  def band(t):return [(o,(1-t)*z+t*b[1]) for (o,z),b in zip(top,bot)]
  strip(top,bot,dark);strip(top,band(.58),green);strip(top,band(.15),silver)
  for i,(a,b,_) in enumerate(LAMPS):
   o=(a[1]+b[1])/2*W
   z=H*(.78*sample(SECTION,o/H)+.22*sample(SECTION,o/H,2))
   width=[20,18,14,8][i]
   line([xy(k*(o-width/2),z+.8),xy(k*(o+width/2),z-.8)],lit,5)
   line([xy(k*(o-width/2),z+.8),xy(k*(o+width/2),z-.8)],white,2)
  if front:
   for o in SOCKETS:
    z=socket(o)[2]
    circle(k*o,z,13.4,'#8995a8');circle(k*o,z+1,12.6,'#e1e3ea');circle(k*o,z,11,'#101e23')
    circle(k*o,z,8,'#193c33')
 poly([(-47,26),(-31,34),(0,36),(31,34),(47,26),(32,-17),(0,-19),(-32,-17)],silver)
 for k in [-1,1]:
  poly([(k*47,26),(k*32,-17),(0,-19),(k*24,5)],'#818895')
  poly([(k*25,26),(k*11,25),(k*5,-2)],green)
  poly([(0,51),(k*16,45),(k*29,33),(0,27)],'#008535')
  poly([(0,51),(k*16,45),(0,27)],'#0ce970' if k<0 else '#006825')
  poly([(k*16,45),(k*29,33),(k*8,30)],'#004625')
 if front:
  poly([(0,0),(-8,24),(0,27),(8,24)],'#f2f3f8')
 else:
  poly([(-23,23),(23,23),(19,-6),(-19,-6)],'#a8aebb')
  for r,c in [(14,'#737c8b'),(12.8,'#f2f3f7'),(10,green),(8,lit),(5,'#deffed')]:circle(0,11,r,c)
elevation(418,True);elevation(1254,False)
text(418,1079,'Front with all four sockets empty',31,ink,True)
text(1254,1079,'Rear with one centred green glow',31,ink,True)
text(418,1329,'Each opening is 22 across. The wing is 48 thick',25,grey)
text(418,1366,f'at the inner pair and {socket(SOCKETS[1])[3]:.0f} thick at the outer pair.',25,grey)
text(1254,1329,'The silver sides meet around a 28-wide ring.',25,grey)
text(1254,1366,'The wings carry the same lights underneath.',25,grey)
text(836,1426,'Measured sketches, before modeling. All sizes use the same nose-to-tail ruler.',22,grey)
page.resize((1672,1460),Image.Resampling.LANCZOS).save(HERE/'ufo-for-alan.jpg',quality=97,subsampling=0)
