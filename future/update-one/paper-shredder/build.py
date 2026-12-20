"""One near wing in roller coordinates. X follows the shafts, Y up, Z toward the leading edge."""
from pathlib import Path
import json, math, struct
from collections import Counter
import numpy as np
import cv2
from shapely import Polygon, constrained_delaunay_triangles
from shapely.geometry.polygon import orient

here=Path(__file__).resolve().parent
out=here.parents[3]/'Vault'/'Shredder'
out.mkdir(exist_ok=True,parents=True)
π=math.pi
C,S=math.cos,math.sin
# Plan and trim. The Z sign follows the right-handed Studio camera.
# Invert the concept's two measured screen directions, then express
# the whole assembly in the roller basis, 29.5 degrees out from the spine.
angle=math.radians(29.5)
def unproject(x,y):
    dx,dy=x-78,y-603
    a=(16*dx-55*dy)/2100-8.13
    b=(28*dx+35*dy)/2100-3.20
    return (round(C(angle)*a+S(angle)*b,3),round(C(angle)*b-S(angle)*a,3))
wing=[unproject(*p) for p in [(78,603),(230,540),(983,396),(567,250)]]
rim=[(-5.14,.31),(2.07,-2.49),(2.25,-2.47),(4.17,2.24),(-4.97,.65)]
slot=[(-3.89,.045),(-3.71,-.206),(1.68,-1.75),(2.16,-1.65),(2.84,-.82),(3.18,.31),(3.19,1.065),(2.93,1.31),(-.88,.823),(-3.69,.30)]
bolts=[(-4.28,.039),(3.57,1.354)]
eye=unproject(854,379)
def ring(cx,cz,r,n=16):return [(cx+r*C(i*2*π/n),cz+r*S(i*2*π/n)) for i in range(n)]
def scaled(loop,sx,sz):return [(x*sx,z*sz) for x,z in loop]
hole=ring(*eye,.264,20)
def charcoal(tex,rng,scale=1):
    tex[0:480*scale]=(61,54,58)
    def top(x,z):return (int((21+(x+8.68)*64)*scale),int((300+64*z)*scale))
    # Fine worn fold edges, a double ink rule at the root and a yellow leading seam.
    def path(points,color,w=1): cv2.polylines(tex,[np.array([top(*p) for p in points])],False,color,w*scale,cv2.LINE_AA)
    def fill(points,color):cv2.fillPoly(tex,[np.array([top(*p) for p in points])],color,cv2.LINE_AA)
    fill([wing[0],wing[1],wing[2],(5.95,2.34),(-5.7,.605)],(247,173,11))
    fill([wing[0],wing[3],(3.13,-4.23),(-6.47,.32)],(38,35,43))
    fill([wing[2],(5.26,2.55),(6.04,2.08)],(255,194,12))
    path([wing[0],wing[1],wing[2]],(255,228,112),2)
    path([wing[2],wing[3],wing[0]],(184,167,154),3)
    path([(6.17,2.62),(2.89,-4.47),(-7.68,.86)],(93,88,94),2)
    path([(5.39,2.48),(5.86,1.69)],(36,30,29),3)
    path([(2.94,-4.22),(4.55,-.62),(4.48,-.15),(3.76,.89)],(27,22,32),3)
    for i in range(1270):
        x,z=rng.uniform(-7,6),rng.uniform(-5,2.2)
        path([(x,z),(x+rng.uniform(.03,.18),z+rng.uniform(-.06,.06))],(69,68,75))
    path(rim+[rim[0]],(23,20,24),10)
    cv2.circle(tex,top(*eye),34*scale,(25,21,20),-1)
    # Keep the original fine, irregular grain at both export resolutions.
    sheet=tex[:480*scale]
    noise=rng.normal(0,1,sheet.shape[:2])
    noise+=cv2.GaussianBlur(noise,(0,0),1.1)*2.1
    sheet[:]=np.clip(sheet.astype(float)+4.2*noise[:,:,None],0,255)

def paint():
    rng=np.random.default_rng(5848)
    # All hard surfaces share the same atlas. Grain lives in local coordinates.
    tex=np.zeros((1024,1024,3),np.uint8)
    def col(mask,c):tex[mask]=c
    def grain(y0,y1,amp):
        noise=rng.normal(0,1,(y1-y0,1024))
        noise+=cv2.GaussianBlur(noise,(0,0),1.1)*2.1
        tex[y0:y1]=np.clip(tex[y0:y1].astype(float)+amp*noise[:,:,None],0,255)
    charcoal(tex,rng)
    # Rim graphic. Both long sides share the same diagonal pitch.
    y,x=np.mgrid[0:186,:1024]
    ax=(x-560)/104.0
    dz=(y-88)/33.
    mask=((ax+dz*.37)%1.04)<.52
    tex[486:672]=np.where(mask[...,None],(255,187,9),(43,39,46))
    for xx,zz in bolts:
        cv2.ellipse(tex,(int(560+104*xx),int(574+33*zz)),(33,11),0,0,360,(46,37,35),-1,cv2.LINE_AA)
    # Painted wear follows the cut and the turn in the pressed steel lip.
    border=np.array([(int(560+104*u),int(88+33*v)) for u,v in rim])
    cv2.polylines(tex[486:672],[border],True,(255,223,131),3,cv2.LINE_AA)
    for _ in range(150):
        x0,y0=rng.integers(90,936),rng.integers(489,665)
        cv2.line(tex,(x0,y0),(x0+4,y0+1),(146,113,57),1,cv2.LINE_AA)
    grain(486,672,4.0)
    # Bands of polished and brushed steel. The UVs travel with the shafts.
    yy,xx=np.mgrid[0:130,:1024]
    rad=np.sqrt((xx-110)**2+(yy-66)**2)
    shade=126+14*np.sin(rad*1.3)+26*np.sin((xx+yy)*.059)
    shade=np.where((rad>50)&(rad<52),213,shade)
    shade=np.where(rad<40,shade*.56,shade)
    tex[678:808]=np.clip(shade[...,None]*[1,.918,.881],0,255)
    # Two half-height bands. Brush marks travel around each axle, lathe
    # grooves circle its circumference, and falloff follows each blade base.
    u=(np.arange(1024)[None,:]-237)/758*5.46-2.73
    v=np.arange(64)[:,None]/62
    for row,sign in [(679,1),(744,-1)]:
        dist=np.abs((u+.25*sign+.5)%1-.5)
        band=120+41*np.cos(2*π*(2*v+.09))+14*np.sin(2*π*5*v)
        band=band+42*np.exp(-((v-.24)/.03)**2)+29*np.exp(-((v-.73)/.056)**2)
        band=band*(.42+.58*np.clip((dist-.105)/.12,0,1))
        band*=np.where(abs(dist-.24)<.009,.38,np.where(abs(dist-.253)<.009,1.35,1))
        for line in [.399,.49]:
            band*=np.where(abs(dist-line)<.009,.55,1)
        band+=np.where((v>.355)&(v<.385),39,0)
        tex[row:row+64,211:]=np.clip(band[:,211:,None]*[1.07,.982,.956],0,255)
    grain(678,808,3)
    # Brushed shoulder, Philips recess and paper stock.
    tex[809:]=(193,188,181)
    cv2.circle(tex,(102,903),83,(236,224,212),-1,cv2.LINE_AA)
    for x,y in [(31,31),(31,-31)]:
        cv2.line(tex,(102-x,903-y+3),(102+x,903+y+3),(255,255,236),18,cv2.LINE_AA)
        cv2.line(tex,(102-x,903-y),(102+x,903+y),(44,35,32),18,cv2.LINE_AA)
        cv2.line(tex,(102-x,903-y),(102+x,903+y),(24,20,24),9,cv2.LINE_AA)
    # Left and right team swatches share the old stock area. White square
    # and circle sit at the original wing sticker centers on the top sheet.
    for start,team in [(216,'red'),(356,'blue')]:
        tex[816:1022,start:start+132]=(214,78,72) if team=='red' else (70,128,214)
        for sign in (-1,1):
            x=round(start+66+sign*3.16*7.4)
            y=round(917+2.572566*10)
            if team=='red':
                cv2.rectangle(tex,(x-7,y-9),(x+7,y+9),(252,252,255),-1)
            else:
                cv2.ellipse(tex,(x,y),(7,9),0,0,360,(252,252,255),-1,cv2.LINE_AA)
    grain(814,1024,3)
    for i,q in enumerate(SOLID.values()):
        tex[845:960,505+42*i:545+42*i]=q
    cv2.imwrite(str(out/'stock.png'),cv2.cvtColor(tex,cv2.COLOR_RGB2BGR))
SOLID={'gold':(255,190,9),'edge':(255,221,87),'honey':(169,88,4),'inside':(33,26,30),'crease':(16,16,24),
       'wall':(78,65,60),'steel':(230,224,221),'dark':(65,56,56),'shine':(201,193,185),'rim':(136,132,139),'page':(248,243,237),'core':(115,105,109)}
if __name__=="__main__":paint()
def uv(key,p):
    x,y,z=p
    if key=='wing':return (21+(x+8.68)*64,300+z*64)
    if key=='tape':return (560+104*x,574+33*z)
    if key=='screw':
        bx,bz=bolts[int(x>0)]
        return (102+(x-bx)*363,903+(z-bz)*363)
    return (524+42*list(SOLID).index(key),890)
parts={}
group='Wing'
def face(n,points,k,coord=None):
    p=np.array(points,float)
    tt=np.array([uv(k,v) for v in p] if coord is None else coord,float)
    for i in range(1,len(p)-1):
        idx=[0,i,i+1]
        a=p[idx]
        normal=np.cross(a[1]-a[0],a[2]-a[0])
        assert np.linalg.norm(normal)>1e-9,(n,a)
        parts.setdefault(group,[]).append((n,a,tt[idx]/1024,normal/np.linalg.norm(normal)))
def plate(n,border,low,high,top,side,bottom='inside',cut=()):
    poly=orient(Polygon(border,cut),sign=1.0)
    assert poly.is_valid,(n,poly)
    for tri in constrained_delaunay_triangles(poly).geoms:
        q=list(orient(tri,sign=1.0).exterior.coords)[:-1]
        face(n,[(x,high,z) for x,z in reversed(q)],top)
        face(n,[(x,low,z) for x,z in q],bottom)
    for loop in [poly.exterior,*poly.interiors]:
        pts=list(loop.coords)
        for (x,z),(u,v) in zip(pts,pts[1:]):
            face(n,[(x,low,z),(x,high,z),(u,high,v),(u,low,v)],side)
def trim(n,outer,inner,y,h,k):
    for i in range(len(outer)):
        a,b=outer[i-1],outer[i]
        c,d=inner[i],inner[i-1]
        face(n,[(q[0],l,q[1]) for q,l in [(a,y),(d,h),(c,h),(b,y)]],k)
def rivet(x,z):
    plate(8,ring(x,z,.23,12),.094,.176,'rim','rim')
    plate(8,ring(x,z,.205,12),.165,.199,'screw','steel')
pan=[(-5.54,.37),(-4.28,-.86),(2.21,-3.96),(3.21,-3.47),(4.48,.36),(4.41,1.83),(3.92,2.15),(-3.02,1.101)]
floor=[(-3.06,.03),(-2.85,-.74),(1.84,-1.21),(2.18,-1.13),(2.85,-.52),(2.94,.55),(2.61,.8),(-2.75,.79)]
mid=[(-3.88,.08),(-2.95,-1),(1.97,-1.96),(2.33,-1.84),(3.18,-.26),(3.16,1.18),(2.97,1.39),(-2.78,.975)]
def chassis():
    plate(1,wing,-.038,0,'wing','gold','wing',[slot,hole])
    plate(2,rim,-.012,.10,'tape','honey','inside',[slot])
    trim(2,scaled(slot,1.014,1.047),slot,.101,.1015,'edge')
    # A closed pan under the diagonal opening. The inboard shoulder
    # is reserved for the connection under the fuselage on the complete skin.
    for i in range(len(pan)):
        for loop,nextloop,y,h in [(pan,mid,-.036,-.73),(mid,floor,-.73,-1.29)]:
            a,b=loop[i-1],loop[i]
            c,d=nextloop[i],nextloop[i-1]
            points=[(q[0],l,q[1]) for q,l in [(a,y),(b,y),(c,h),(d,h)]]
            face(3,points,'inside')
            face(3,points[::-1],'inside')
    for i in range(len(floor)):
        a,b=floor[i-1],floor[i]
        pts=[(x,-1.29,z) for x,z in [(0,0),a,b]]
        face(3,pts,'wing')
        face(3,pts[::-1],'crease')
    for point in bolts:rivet(*point)
    for sign in (-1,1):
        high=.239 if sign>0 else -.199
        mount=[(sign*2.61,-.747),(sign*2.78,-.747),(sign*2.78,.755),(sign*2.61,.755)]
        plate(3,mount,high-.727,high,'wall','dark')
    # A deep guide under the overhang, beyond the free sweep of the teeth.
    plate(3,[(-.86,-1.006),(1.97,-1.906),(2.28,-1.03)],-.73,-.055,'dark','wall')
    plate(9,ring(*eye,.48,20),-.016,.046,'gold','honey','inside',[hole])
    trim(9,ring(*eye,.47,20),ring(*eye,.435,20),.047,.0475,'edge')
    trim(9,ring(*eye,.289,20),hole,.048,.047,'edge')
def axle(sign):
    n=4 if sign==1 else 5
    # Local vertices along X. The saved pivot lies on both bearing centers.
    def disk(x0,x1,contour,which):
        size=len(contour)
        for x,rev in [(x0,True),(x1,False)]:
            for f in constrained_delaunay_triangles(Polygon(contour)).geoms:
                p=list(orient(f,sign=-1.0 if rev else 1.0).exterior.coords)[:-1]
                face(which,[(x,y,z) for y,z in p],'steel',[(110+126*y,744+126*z) for y,z in p])
        for i,(a,b) in enumerate(contour):
            c,d=contour[(i+1)%size]
            # Tangential then axial gives the outward side.
            v=(680 if sign==1 else 745)+61*i/size;w=v+61/size
            key=None
            if which>5:
                key=['rim','shine','steel','dark'][i%4 if sign==1 else (2-i)%4]
            uvset=[(237,v),(237,w),(995,w),(995,v)] if key is None else None
            face(which,[(x0,a,b),(x0,c,d),(x1,c,d),(x1,a,b)],key,uvset)
    disk(-2.73,2.73,ring(0,0,.28,12),n)
    for j in range(5):
        a=j-2-.25*sign
        gear=[]
        for i in range(8):
            for f,r in [(0,.33),(.12,.47),(.475,.47),(.67,.33)]:
                t=(i+f)*π/4
                gear.append((r*C(t),sign*r*S(t)))
        if sign==-1:gear.reverse()
        disk(a-.12,a+.12,gear,n+2)
    for x in [-2.52,2.52]:
        disk(x-.109,x+.109,ring(0,0,.35,10),n)

def classic():
    # Model coordinates are the same as in AircraftPieces. Reserve a small
    # UV offset for the white nose cap, fin and stripes on an unskinned dart.
    source=json.loads((out/'classic.json').read_text())
    for key,piece in source.items():
        accent='accent' in key
        for tri in piece['faces']:
            pts=np.array([piece['points'][i] for i in tri])
            xyz=(pts-[0,-.85,-7.65])*.137
            pixels=[(365.634+40.42*x,400.25+40.42*z) for x,y,z in pts]
            # Accent pieces occupy a separate UV band in the study mesh.
            if accent:pixels=[(u,772+(v)*.32) for u,v in pixels]
            if np.linalg.norm(np.cross(xyz[1]-xyz[0],xyz[2]-xyz[0]))>1e-9:
                face(10,xyz,None,pixels)

def scrap():
    marks=[-.57,-.375,-.125,.125,.375,.57]
    for l,r in zip(marks,marks[1:]):
        def point(x,i,y):
            x+=.00026 if x==l else -.00026
            f=i/3
            t=.11*S(12*x)+.09*C(21*x)
            z=.16+t+(1.24-t+.08*S(32*x))*f
            return x,y+.079*(S(23*x+4*f)+C(13*f+x*6)+1.5),z
        def piece(f):
            face(11,f,None,[(365.634+425*x,150+300*z) for x,y,z in f])
        for j in range(3):
            for h in [0,.014]:
                f=[point(x,i,h) for x,i in [(l,j),(l,j+1),(r,j+1),(r,j)]]
                piece(f if h else f[::-1])
            for x in (l,r):
                f=[point(x,i,h) for i,h in [(j,0),(j+1,0),(j+1,.014),(j,.014)]]
                piece(f if x==l else f[::-1])
        for i in (0,3):
            f=[point(x,i,h) for x,h in [(l,0),(l,.014),(r,.014),(r,0)]]
            piece(f if i==0 else f[::-1])

def ribbons():
    # Each lane traces one slice of the top-sheet print, nose first.
    for lane in range(9):
        for j in range(10):
            corners=[(lane+edge,0,(j+delta)/10) for edge,delta in [(0,0),(0,1),(.84,1),(.84,0)]]
            face(12,corners,None,[(92+61*x,100+560*z) for x,y,z in corners])

def save(name,faces):
    pts=np.vstack([f[1] for f in faces])
    hi,lo=pts.max(axis=0),pts.min(axis=0)
    center=(hi+lo)*.5
    vertices={}
    indices=[]
    for part,p,q,n in faces:
        assert np.all(q>=0) and np.all(q<=1.0),(name,part,q)
        for pos,tex in zip(p,q):
            if name in ('Paper','Scrap','TrailSample'):
                # Keep the folds flexible. No split UV or normal seams along
                # an individual strip, including the very thin closing edge.
                n=(0,1,0)
            tangent=np.cross(np.array(n,float),(0,0,1) if abs(n[2])<.92 else (0,1,0))
            tangent/=np.linalg.norm(tangent)
            raw=struct.pack('<8f4b',*(pos-center),*n,*tex,*np.round(tangent*127).astype(int),127)
            indices.append(vertices.setdefault(raw,len(vertices)))
    with (out/(name+'.mesh')).open('wb') as f:
        f.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,len(vertices),len(faces)))
        f.writelines(vertices)
        f.write(np.array(indices,dtype='<u4').tobytes())
    return dict(vertices=len(vertices),size=(hi-lo).round(7).tolist(),center=center.round(7).tolist(),triangles=len(faces))
def build():
    global group
    group='Wing'
    chassis()
    group='Front'
    axle(1)
    group='Rear'
    axle(-1)
    group='Paper'
    classic()
    group='Scrap'
    scrap()
    group='TrailSample'
    ribbons()
    data=dict(parts={},views=[[-27,34,22,-1.16,0,.41],[-29,44,13.6,-.42,0,-.01],[119.5,26,22.5,-1.1,-.23,0],[-24,-37,22,-1,-.32,.26]])
    registry=json.loads((here.parent/'assets/registry.json').read_text())['images']
    data['shaped']={key:next(v['id'] for p,v in registry.items() if p.startswith(folder) and p.endswith(file))
        for key,folder,file in [('toybox_cursed_plush','CursedPlush/','/Plush.png'),('toybox_wind_up_rex','WindUpRex/','/Tin.png')]}
    for name,faces in parts.items():
        data['parts'][name]=save(name,faces)
        print(name,dict(Counter(f[0] for f in faces)),len(faces))
    data['triangles']=sum(len(g) for name,g in parts.items() if name!='TrailSample')
    print('Total',data['triangles'],'remainder after both',8000-2*data['triangles'])
    assert .84-.47-.28>.089 and .5-.24>=.26
    assert data['triangles']<=3100
    (out/'index.json').write_text(json.dumps(data))
if __name__=='__main__':build()
