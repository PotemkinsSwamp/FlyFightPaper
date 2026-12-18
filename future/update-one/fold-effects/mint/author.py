"""Author Mint Condition's local review assets. No upload or place edits."""
from pathlib import Path
from math import pi,cos,sin
import struct
import argparse
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from shapely.geometry import Polygon,box
from shapely import constrained_delaunay_triangles
from shapely.geometry.polygon import orient
import cv2

HERE=Path(__file__).parent
rng=np.random.default_rng(164)
class Mesh:
    def __init__(self):
        self.points=[]
        self.tri=[]
    def v(self,pos,normal,uv):
        self.points.append((*pos,*normal,*uv))
        return len(self.points)-1
    def quad(self,a,b,c,d):
        self.tri.extend([(a,b,c),(c,d,a)])
    def save(self,file):
        with (HERE/(file+'.mesh')).open('wb') as f:
            f.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,len(self.points),len(self.tri)))
            for v in self.points:f.write(struct.pack('<8f4B',*v,255,255,255,255))
            for tri in self.tri:f.write(struct.pack('<III',*tri))
        print(file,len(self.tri),'triangles')

def slab(poly,depth,name):
    m=Mesh()
    x0,y0,x1,y1=poly.bounds
    for t in constrained_delaunay_triangles(poly).geoms:
        pts=list(orient(t,sign=1).exterior.coords)[:-1]
        for side in [1,-1]:
            m.tri.append([m.v((x,y,side*depth/2),(0,0,side),((x-x0)/(x1-x0),(y1-y)/(y1-y0))) for x,y in pts[::side]])
    for ring in [poly.exterior,*poly.interiors]:
        for a,b in zip(ring.coords,list(ring.coords)[1:]):
            n=np.array([b[1]-a[1],a[0]-b[0],0.])
            n/=np.linalg.norm(n)
            m.quad(*[m.v((*pt,z*depth/2),n,(.002,.001)) for pt,z in [(a,-1),(b,-1),(b,1),(a,1)]])
    m.save(name)

def stamp():
    pts=[(-3.32,-.21),(-2.97,.12),(-3.11,.66),(-2.42,.81),(-2.11,1.16),(-1.54,.94),(-.92,1.17),(-.52,.96),(.18,1.16),(.48,.98),(1.28,1.17),(1.7,.93),(2.39,1.16),(2.72,.82),(3.28,.75),(3.09,.19),(3.35,-.30),(2.84,-.56),(2.58,-1.09),(2.15,-.94),(1.54,-1.16),(1.20,-.94),(.56,-1.16),(-.01,-.96),(-.56,-1.17),(-.99,-.98),(-1.73,-1.17),(-2.06,-.94),(-2.72,-1.14),(-2.80,-.64)]
    p=orient(Polygon(pts).buffer(-.074).buffer(.074,quad_segs=3))
    slab(p,.065,'Stamp')
    im=Image.new('RGB',(1420,490),'#ffe3ae')
    draw=ImageDraw.Draw(im)
    x0,y0,x1,y1=p.bounds
    def proj(l):return [(1420*(x-x0)/(x1-x0),490*(y1-y)/(y1-y0)) for x,y in l]
    draw.polygon(proj(p.buffer(-.106).exterior.coords),'#ce111e')
    draw.polygon(proj(p.buffer(-.16).exterior.coords),'#ed2425')
    text='FOLDED!'
    font=ImageFont.truetype(str(HERE.parents[4]/'Vault/PilotCards/Kalam-Bold.ttf'),256)
    l,t,r,b=draw.textbbox((0,0),text,font=font)
    draw.text(((1420-r-l)/2,(490-t-b)/2+4),text,'#ae1216',font=font,stroke_width=7)
    draw.text(((1420-r-l)/2,(490-t-b)/2-4),text,'#fff0c9',font=font,stroke_width=5)
    stock(im,'Label')

def stock(im,name):
    w,h=im.size
    a=np.array(im).astype('float32')
    for size,power in [(1,6),(3,4),(9,3),(42,3)]:
        noise=rng.standard_normal((h//size,w//size),dtype='float32')
        a+=cv2.resize(noise,(w,h),interpolation=cv2.INTER_CUBIC)[:,:,None]*power
    im=Image.fromarray(a.clip(0,255).astype('uint8'))
    im.save(HERE/(name+'.png'))

def card():
    w,h=24,15.84
    def rect(a,b,r):
        return box(-a/2+r,-b/2+r,a/2-r,b/2-r).buffer(r,quad_segs=9)
    slot=box(-1.72,6.96,1.72,6.98).buffer(.33,quad_segs=7).union(box(-.05,6.91,.05,7.07).buffer(.52,quad_segs=7))
    outline=rect(w,h,1.46)
    p=orient(outline.difference(slot))
    slab(p,.18,'Card')
    im=Image.new('RGB',(1600,1056),'#c3844a')
    d=ImageDraw.Draw(im)
    def proj(x,y):return ((x+12)/24*1600,(7.92-y)/15.84*1056)
    def polygon(pts,c):d.polygon([proj(x,y) for x,y in pts],c)
    polygon(outline.buffer(-.035).exterior.coords,'#ffe5ba')
    polygon(outline.buffer(-.185).exterior.coords,'#10bbcc')
    for mid,width,col in [(0,1.53,'#ffe7bf'),(.53,.46,'#ef292a'),(-.69,.46,'#e4252c')]:
        polygon([(x,x*.104+mid+t*width-.43) for x,t in [(-11.85,-1),(11.85,-1),(11.85,1),(-11.85,1)]],col)
    points=[]
    for i in range(38):
        a=i*pi/19
        r=1 if i%2==0 else .63
        points.append((9.88*r*cos(a),6.84*r*sin(a)-.43))
    polygon(points,'#efa323')
    polygon([(x,y+.095) for x,y in points],'#ffda26')
    polygon(slot.buffer(.085).exterior.coords,'#ffe4b2')
    polygon(slot.exterior.coords,'#98522e')
    for j in range(760):
        point=outline.exterior.interpolate(rng.random(),normalized=True)
        x,y=proj(point.x,point.y)
        a=rng.uniform(.003,.032)
        x2,y2=proj(point.x*(1-a),point.y*(1-a))
        d.line([(x,y),(x2,y2)],'#ffedc4',int(rng.integers(1,6)))
        if j%12==0:
            d.line([(x2,y2),(x2+rng.uniform(-12,12),y2+rng.uniform(-12,12)),(x2+rng.uniform(-22,22),y2+rng.uniform(-22,22))],'#e5ebc9',1)
    for j in range(380):
        x,y=rng.uniform(0,1600),rng.uniform(0,1056)
        d.line((x,y,x+rng.uniform(-3,3),y+rng.uniform(-3,3)),'#efdfae',1)
    stock(im,'Stock')

def star():
    m=Mesh()
    for i in range(10):
        def edge(j):
            t=pi/2+pi*j/5
            r=.5 if j%2==0 else .256
            return (r*cos(t),r*sin(t),-.045)
        a,b=edge(i),edge(i+1)
        c=(0,0,.09)
        n=np.cross(np.subtract(b,a),np.subtract(c,a))
        n/=np.linalg.norm(n)
        m.tri.append([m.v(p,n,(0,0)) for p in (a,b,c)])
        m.quad(*[m.v(p,(0,0,-1),(0,0)) for p in [a,(*a[:2],-.09),(*b[:2],-.09),b]])
    m.save('Foil')
def shell():
    # One fixed topology. In the rest shape X indexes nose to tail,
    # Y is the normalized transverse rail and Z identifies the forming ring.
    mesh=Mesh()
    rows=[]
    for j in range(12):
        ring=[]
        # Nose to tail on the lower edge, around the end, return above.
        for i in range(89):
            if i<=32: x,y=i/32-.5,-1
            elif i<44:
                t=(i-32)*pi/12
                x,y=.5+.06*sin(t),-cos(t)
            elif i<=76:x,y=.5-(i-44)/32,1
            else:
                t=(i-76)*pi/12
                x,y=-.5-.06*sin(t),cos(t)
            nx,ny,nz=(x-min(.5,max(-.5,x)))*16.67,y,(.3 if 4<=j<=6 else 1.9)
            n=np.array([nx,ny,nz]);n/=np.linalg.norm(n)
            ring.append(mesh.v((x*16,y*6,j*.4-2.2),n,(i/88, .012+.04*j)))
        rows.append(ring)
        if j:
            for i in range(88):
                mesh.quad(rows[j-1][i],rows[j-1][i+1],ring[i+1],ring[i])
    # A continuous reflection across the crown uses its own projection.
    ring=[mesh.v(mesh.points[i][:3],(0,0,1),(.5+mesh.points[i][0]/18.1,.75-mesh.points[i][1]/27)) for i in ring]
    # Cross rails let the high central ridge roll off towards much thinner wings.
    last=ring[:33]
    for h in [-.78,-.63,-.43,0,.43,.63,.78,1.]:
        top=[]
        for i in range(33):
            if h==1:
                top.append(ring[76-i])
                continue
            x=i*.5-8
            top.append(mesh.v((x,h*6,2.2),(0,0,1),(.5+x/18.1,.75-h*6/27)))
        for i in range(32):
            mesh.quad(last[i],last[i+1],top[i+1],top[i])
        last=top
    for start in (32,76):
        for i in range(1,11):
            mesh.tri.append([ring[start],ring[start+i],ring[start+i+1]])
    mesh.save('Shell')
    y,x=np.mgrid[0:512,0:1024]
    u=x/1023
    v=(y/511-.012)/.04
    def line(pos,width):
        return np.exp(-((v-pos)/width)**2)
    def gleam(pos,width):
        return np.exp(-((u-pos)/width)**2)
    g=np.clip(.29+gleam(.61,.05)+gleam(.83,.069)+.53*gleam(.042,.039)+gleam(.34,.016)+.72*gleam(.445,.028)+.7*gleam(.19,.023),0,1)
    # Broken glints, blue edge refraction, almost clear over the center.
    light=(line(1,.43)*.78+line(3.8,.38)*.68+line(7.6+.49*np.sin(u*22),.79)*1.5+line(8.88,.48)*.42)*(.31+g)
    dark=line(2.45,.49)*.18+line(5.3,.98)*.39+line(9.2,.5)*.05
    base=.065+line(6,3)*.19
    alpha=np.clip(base+light+dark,0,.95)
    tex=np.stack([(light*255+dark*s+base*b)/np.maximum(.001,light+dark+base) for s,b in [(12,135),(60,218),(86,255)]]+[255*alpha],-1)
    # A pair of soft, oblique window catches above the clear center.
    a=u+.39*(y/511-.75)
    sweep=.23*np.exp(-((a-.33)/.045)**2)+.34*np.exp(-((a-.39)/.012)**2)+.16*np.exp(-((a-.79)/.046)**2)
    tex[256:,:,:3]=[194,233,255]
    tex[256:,:,3]=255*(.047+sweep[256:,:])
    Image.fromarray(tex.clip(0,255).astype('uint8')).save(HERE/'Shine.png')

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('--local-content',type=Path)
    args=ap.parse_args()
    card()
    stamp()
    star()
    shell()
    if args.local_content:
        out=args.local_content/'textures/mint_review'
        assert args.local_content.name=='content' and args.local_content.is_dir()
        out.mkdir(exist_ok=True,parents=True)
        for name in ['Card.mesh','Shell.mesh','Stamp.mesh','Foil.mesh','Stock.png','Shine.png','Label.png']:
            (out/name).write_bytes((HERE/name).read_bytes())
