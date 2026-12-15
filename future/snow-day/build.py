"""Bake a removable winter finish for the local Classroom City rehearsal."""
from pathlib import Path
from math import sin, cos, pi, hypot, sqrt
import base64
import struct
import xml.etree.ElementTree as ET
import numpy as np

HERE = Path(__file__).resolve().parent
WORK = HERE.parents[2]
SOURCE = WORK.parent / 'update-one/Vault/trial-classroom.rbxlx'
OUT = WORK / 'FlightTest/SnowDay-FlightTest.rbxlx'
TAU = 2*pi
SNOW = ['466397','7794CE','9FBAF0','C4DDFF','E4EEFF']
ICE = ['13458D','257FBF','4CBBE9','9FDCF6','E3FFFF']
def color(pal, f):
    i=max(0,min(len(pal)-1,round(f)))
    return bytes.fromhex(pal[i])

class Skin:
    """An offline triangle surface. Shared vertices smooth the snow rolls."""
    def __init__(self):
        self.points=[]
        self.faces=[]
    def point(self,p,c):
        self.points.append((p,c))
        return len(self.points)-1
    def tri(self,a,b,c):
        self.faces.append((a,b,c))
    def strip(self,a,b,loop=False):
        assert len(a)==len(b)
        for j in range(0 if loop else 1,len(a)):
            self.tri(a[j-1],a[j],b[j])
            self.tri(a[j-1],b[j],b[j-1])
    def pack(self):
        pos=np.array([p for p,c in self.points])
        mid=(pos.max(0)+pos.min(0))/2
        faces=np.array(self.faces)
        a,b,c=pos[faces].transpose(1,0,2)
        normals=np.cross(b-a,c-a)
        assert np.all(np.linalg.norm(normals,axis=1)>1e-7)
        total=np.zeros_like(pos,dtype=float)
        for col in faces.T: np.add.at(total,col,normals)
        length=np.linalg.norm(total,axis=1)
        assert min(length)>0 and len(pos)<65536 and len(faces)<20000
        dirs=np.rint(127*total/length[:,None])
        raw=bytearray(struct.pack('<3fHH',*mid,len(pos),len(faces)))
        for i,(p,rgb) in enumerate(self.points):
            raw+=struct.pack('<3f3b3s',*(pos[i]-mid),*map(int,dirs[i]),rgb)
        raw+=faces.astype('<u2').tobytes()
        for row in getattr(self,'frames',[]):raw+=struct.pack('<13f',*row)
        return base64.b64encode(raw).decode()

def side(i,x,y,r):
    return [(x,y,r),(-r,y,x),(-x,y,-r),(r,y,-x)][i%4]

def roof(s):
    # Measured blue paper goes from Y417.6 at the eave to 488.4 below the cone.
    # One continuous cap. The wavy outer edge rolls under and penetrates the roof.
    rows=[[] for _ in range(8)]
    for i in range(4):
        for k in range(40):
            t=k/20-1
            u=i+k/40
            scallop=.78*sin(3*pi*u+.64*sin(4*pi*u))+.35*cos(7*pi*u)+.19*sin(11*pi*u)
            tongue=4.5*max(0,cos(3*pi*u+.9))**2
            end=51+5.2*scallop+tongue+4*cos(TAU*u/4)-7*abs(t)**7
            h=5.8+.48*scallop+.42*cos(21*u)
            for j,(r,depth,tone) in enumerate([(15,-3.5,1),(16,2.6,2),(22,h+.5,4),
                    ((end+20)*.5,h+.3,3),(end-5,h,4),(end-1.4,h*.74,3),
                    (end+.8,h*.39,2),(end-.1,-1.3,0)]):
                y=488.4-(r-17.1)*70.8/63.86+depth
                rows[j].append(s.point(side(i,t*r,y,r),color(SNOW,tone+.30*scallop)))
    for a,b in zip(rows,rows[1:]): s.strip(b,a,True)
    # Shallow ridges of snow hug the sloping paper immediately above the ice.
    for i in range(4):
        for sign in [-1,1]:
            rows=[[] for _ in range(6)]
            for k in range(15):
                t=k/14
                x=sign*(37+39*t)
                wave=sin(13*t+3*i+sign)+.35*cos(26*t)
                width=(5.8+1.4*wave)*(.1+sin(pi*t)**.55)
                for j,(f,dy,c) in enumerate([(1,-.6,0),(.78,1.7,3),(.32,3.1,4),(.02,2.7,3),(-.14,1,1),(.06,-2,0)]):
                    r=80.85-width*f
                    y=417.65+max(0,80.85-r)*1.11+dy*(.82+.16*wave)
                    if k in (0,20):y-=3
                    rows[j].append(s.point(side(i,x,y,r),color(SNOW,c)))
            for a,b in zip(rows,rows[1:]):
                if sign==1:s.strip(b,a)
                else:s.strip(a,b)

def spire(s,x,z,y,r,h,seed):
    # Cut faces and a small off-centre tip. One bright facet against a dark one.
    shades=['CEF8FF','57BDDE','A2ECFF','349AC9','65C8FA','E6FEFF']
    def v(j,level):
        a=TAU*j/6+.41*seed
        scale,drop=((.92,-.08), (1,.14),(.54,.48),(.035,1))[level]
        return x+r*(scale*cos(a)+.18*drop),y-drop*h,z+r*(scale*sin(a)-.09*drop)
    for j in range(6):
        bands=[]
        for k in range(4):
            shade=bytes.fromhex(shades[(j+seed)%6]) if k in (1,2) else color(ICE,4 if k==3 else 1)
            bands.append([s.point(v(n,k),shade) for n in [j,j+1]])
        for a,b in zip(bands,bands[1:]): s.strip(a,b)

def icicles(s):
    for i in range(4):
        for sign in [-1,1]:
            for j,x in enumerate([48,56,65]):
                h=([11,23,15] if sign==1 else [15,10,20])[j]+1.5*sin(i*2+sign*j)
                a,y,b=side(i,x*sign,415.8,78.2)
                spire(s,a,b,y,2.1+h*.044,h,i+j)
                # A shorter folded facet along the lit side of each base.
                spire(s,a+1.9,b-.7,y,1.24,h*.54,i+j+3)

def soft_strip(s,i,start,end,r,width,base,h,seed):
    # One bank swept along a ledge. A soft roll hangs down over its outer lip.
    rows=[[] for _ in range(8)]
    steps=max(6,round((end-start)/5))
    for k in range(steps+1):
        t=k/steps
        x=start+(end-start)*t
        w=sin(seed+15*t)+.6*cos(29*t+seed*2)+.28*sin(46*t)
        roll=width*(.95+.055*w)
        thick=h*(.93+.10*w)*(.6+.40*min(1,18*min(t,1-t))**.5)
        for j,(z,y,c) in enumerate([(-1,-.7,0),(-.95,.72,2),(-.67,.98,3),(-.23,1,4),(-.02,.87,3),(.08,.45,2),(.086,-.12,1),(-.04,-.46,0)]):
            yy=base+y*thick
            if k in (0,steps): yy-=h*.65
            rows[j].append(s.point(side(i,x,yy,r+roll*z+.37*w),color(SNOW,c+.29*w)))
    for a,b in zip(rows,rows[1:]): s.strip(b,a)

def ledges(s):
    for i in range(4):
        # Actual exposed studs are lower than the ends under the red posts.
        soft_strip(s,i,-44,44,74.35,15,326.45,4.65,3*i)
        soft_strip(s,i,-63,63,102.9,13,194.82,4.3,3*i+1)
        soft_strip(s,i,64,101,102.9,19,198.8,3.8,3*i+2)
        soft_strip(s,i,-90,-64,102.9,12,198.8,3.5,3*i+4)

# Local horizontal radii follow the real fountain mesh's unequal X/Z scaling.
def bowl(x,y,z):
    a,b=x*41.283/24,z*40.207/24
    return -215+.583506*a+.812109*b,y,225-.812109*a+.583506*b

def radial(s,profile,fn,count):
    last=None
    for row in profile:
        ring=[]
        for k in range(count):
            p,c=fn(TAU*k/count,*row)
            ring.append(s.point(p,c))
        if last: s.strip(last,ring,True)
        last=ring

def rims(s):
    for i,(inner,outer,y) in enumerate([(10.26,11.85,5.34),(6.31,7.64,12.55),(3.46,4.45,19.84)]):
        def ring(a,t,dh,c):
            w=sin(a*6+i)+.45*sin(a*13+2*i)+.25*cos(21*a)
            r=inner+t*(outer-inner)+.11*w
            d=(1.33-.16*i)*(.90+.28*w+.17*cos(3*a+i))
            return bowl(cos(a)*r,y+dh*d-.08,sin(a)*r),color(SNOW,c+.26*w)
        radial(s,[(0,-.6,0),(-.08,.34,1),(.1,.84,3),(.39,1,4),(.78,.94,3),
               (1,.54,2),(1.04,-.2,1),(.88,-.57,0)],ring,64-12*i)

def vein(s,pts,width,position):
    last=None
    for i,(x,z) in enumerate(pts):
        a,b=pts[max(i-1,0)],pts[min(i+1,len(pts)-1)]
        dx,dz=b[0]-a[0],b[1]-a[1]
        scale=width*(1-.93*i/(len(pts)-1))/hypot(dx,dz)
        edge=[s.point(position(x+dz*scale*f,z-dx*scale*f),color(ICE,c)) for f,c in [(1,4),(-.45,3),(-1,0)]]
        if last:s.strip(last,edge)
        last=edge

def frozen(s):
    for i,(r,y) in enumerate([(10.04,3.53),(6.29,11.34),(3.55,18.86)]):
        def disk(a,f,dh,tone):
            return bowl(r*f*cos(a),y+dh,r*f*sin(a)),color(ICE,tone+.46*sin(4*a+i)+.16*cos(7*a))
        radial(s,[(.04,.26,0),(.32,.27,1),(.72,.27,2),(.96,.28,1),(1,.29,3),(1,-.16,0)],disk,48-8*i)
        for j in range(5-i):
            a=j*TAU/(5-i)+i*.2
            def p(x,z):
                return bowl(r*(x*cos(a)-z*sin(a)),y+.32,r*(z*cos(a)+x*sin(a)))
            vein(s,[(.98,.03),(.84,.12),(.73,.08),(.67,.20),(.36+.04*j,.22)],.018,p)
            vein(s,[(.73,.08),(.71,-.03),(.62,-.11)],.012,p)

def frost_patch(q):
    return q*pi/2+[.295,1.29,.23,.32][q]

def park(s):
    # Keep a ploughed edge on each spoke and on the 5-stud ring walk.
    # The inner and outer banks are continuous across each lawn. The outer
    # skirt runs toward the street, stopping short of the surrounding lots.
    profile=[(0,-.2,0),(.013,.33,1),(.045,.75,2),(.11,1,4),(.24,.91,3),
             (.40,.86,3),(.57,.9,3),(.74,.95,4),(.90,1,4),(.96,.74,3),
             (.988,.32,1),(1,-.2,0)]
    for q in range(4):
        for outer in (False,True):
            rows=[[] for _ in profile]
            samples=46 if outer else 32
            for k in range(samples+1):
                t=k/samples
                u=t*pi/2
                if outer:
                    # Ease outward around the back of each bench.
                    gap=max(0,abs(u-pi/4)-.055)
                    near=58.65+(11.35*max(0,1-(gap/.103)**2)**2 if q!=3 else 0)
                    far=[101,94,91,93][q]+[15,15,12,17][q]*sin(2*u)**2
                    far+=1.48*sin(u*13+q)+.78*sin(27*u)
                    if q==0:far-=6*t**2
                    if q==1:
                        # Southern pavement and the pencil-case bridge footprint.
                        far-=6*(1-t)**2+4.3*max(0,1-abs(t-.34)*4)
                        far=min(far,91+25*min(1,max(0,.91-t)*5))
                    if q==3:far=min(far,92+38*t*t)
                else:
                    near=24.48
                    far=52.88
                for j,(v,lip,tint) in enumerate(profile):
                    r=near+v*(far-near)
                    # The path is straight at both ends of a sector.
                    inset=(2.99+.31*sin(r*.32+q)+.11*sin(r*.79))/r
                    a=q*pi/2+inset+(pi/2-2*inset)*u/(pi/2)
                    x,z=r*cos(a),r*sin(a)
                    terrain=sin(.157*x+.093*z)+.52*cos(.31*z-.08*x)+.24*sin(.36*x+.46*z)
                    h=(2.65 if outer else 2.14)+.52*terrain
                    # A higher lee ridge builds against the outer trees.
                    if outer:
                        h+=1.50*max(0,1-abs(r-81)/13)**2
                        # Just a dusting at the seats, full drifts behind them.
                        if q!=3:h*=.43+.57*min(1,gap*6+abs(r-68)*.09)
                    else:
                        # Preserve small, uneven windows onto the existing ice.
                        angle=a-frost_patch(q)
                        basin=hypot((r*cos(angle)-37)/9.45,r*sin(angle)/6.2)
                        h*=min(1,max(-.18,(basin-[.89,.67,.73,.62][q])*2.7))
                    edge=min(1,k/2,(samples-k)/2)
                    y=.6+lip*h*sqrt(edge)
                    if j==0 or j==len(profile)-1 or k in (0,samples):y=.44
                    shade=tint+.38*terrain-(1-edge)*2
                    if h<1:shade-=1.15
                    rows[j].append(s.point((-215+x,y,225+z),color(SNOW,shade)))
            for a,b in zip(rows,rows[1:]):s.strip(a,b)

def dusting(s,city):
    # Work in each prop's own axes. Keep the seats and crowns attached
    # even when individual trees have different sizes and rotations.
    def cap(center,radius,thickness,phase,count):
        def dome(a,f,h,tint):
            extent=.84+.11*cos(3*a+phase)+.046*sin(5*a)
            r=radius*f*extent
            y=sqrt(radius**2-r**2)+h*thickness
            return local(center[0]+r*cos(a),center[1]+y,center[2]+r*sin(a)),color(SNOW,tint)
        radial(s,[(.015,1,4),(.6,.93,4),(.94,.60,3),(1,.20,2),(.87,-.75,0)],dome,count)
    for it in city.findall('Item'):
        kind=name(it)
        if kind not in ('tree-bushy','tree-lollipop','bench'):continue
        p=it.find('Properties')
        cf=np.array([float(v.text) for v in p.find('CoordinateFrame[@name="CFrame"]')])
        x,y,z=cf[:3]
        if hypot(x+215,z-225)>133:continue
        sx,sy,sz=[float(v.text) for v in p.find('Vector3[@name="size"]')]
        def local(a,b,c):
            return cf[:3]+cf[3:].reshape(3,3)@[a,b,c]
        if kind=='tree-lollipop':
            cap((0,sy*.123,0),sy*9.8/26,sy*.078,x,20)
        elif kind=='tree-bushy':
            for dx,dy,dz,r in [(0,.346,.11,4),(-.21,.27,.18,3.6),(.24,.273,.20,3.5)]:
                cap((dx*sx,dy*sy,dz*sz),r*sy/26,sy*.057,z+dx,10)
        else:
            # Rounded packed snow along both slats and the narrow back rail.
            for at,depth,top,h in [(-.15,.35,0,.66),(.225,.072,.45,.33)]:
                last=None
                for i in range(12):
                    u=i/11
                    edge=min(1,u*9,(1-u)*9)
                    row=[]
                    for v,th,c in [(-1,-.44,1),(-.93,.55,2),(-.53,1,4),(.68,.94,3),(.97,.52,2),(1,-.42,0)]:
                        row.append(s.point(local((u-.5)*sx*.95,top*sy+h*(edge*th-.23*(1-edge)+.075*sin(i+z)),sz*(at+v*depth)),color(SNOW,c)))
                    if last:s.strip(last,row)
                    last=row

def glaze(s):
    for q in range(4):
        a0=frost_patch(q)
        def local(x,z,y=.79):
            return (-215+x*cos(a0)-z*sin(a0),y,225+x*sin(a0)+z*cos(a0))
        def patch(a,f,y,c):
            r=f*(1+.09*cos(4*a+q)+.1*sin(3*a-q))
            return local(37+(9.8+1.5*sin(q*1.8))*r*cos(a),min(8,36*sin(a0-q*pi/2)-3.6)*r*sin(a),y),color(ICE,c+.46*cos(4*a+q))
        radial(s,[(.01,.74,2),(.66,.73,1),(.90,.72,2),(1,.53,4)],patch,26)
        vein(s,[(30,-2),(34,1.1),(38,.25),(39,2),(42,3.8)],.22,local)
        vein(s,[(38,.25),(39,-2),(41,-2.4)],.14,local)

def name(i):
    return i.findtext('Properties/string[@name="Name"]')

def add(parent,kind,n,value=None):
    it=ET.SubElement(parent,'Item',{'class':kind,'referent':'SnowStudy_'+n})
    p=ET.SubElement(it,'Properties')
    ET.SubElement(p,'string',name='Name').text=n
    if value is not None: ET.SubElement(p,'string',name='Value').text=value
    return it

layers=[('Crown',roof),('Eaves',icicles),('Shelves',ledges),('Rims',rims),
        ('Basin',frozen),('Banks',park),('Glaze',glaze)]

def validate_city(doc):
    # Do not apply these fitted overlays to a different version of the town.
    world=doc.find('Item[@class="Workspace"]')
    expected={'bell-tower/39-roof-front-left':(40.48,451.715,40.48,80.96,73.37,80.96),
              'fountain':(-215,10.609,225,41.283,20.019,40.207),
              'Rug7_9':(-250,.3,250,100,.6,100),
              'bell-tower/34-posts-front-left':(59.46,375.82,59.46,30.36,78.43,30.36),
              'bell-tower/25-lower-bricks-front-left':(51.58,194.6,51.58,102.85,12,102.85)}
    for it in world.iter('Item'):
        n=name(it)
        if n not in expected:continue
        p=it.find('Properties')
        xyz=[float(v.text) for f in ('CFrame','size') for v in p.find('*[@name="'+f+'"]') if v.tag in ('X','Y','Z')]
        assert np.allclose(xyz,expected.pop(n),atol=.02), (n,xyz)
    assert not expected,expected
    assert any(name(it)=='Trial' for it in doc.iter('Item'))

def preview_swatches(doc):
    # Keep the original world and every baked appearance. The private
    # cosmetic library includes unbaked swatches which would otherwise
    # initiate thousands of automatic Studio texture pack requests.
    service=doc.find('Item[@class="ReplicatedStorage"]')
    root=next(c for c in service.findall('Item') if name(c)=='FlyFightPaper')
    library=next(c for c in root.findall('Item') if name(c)=='Assets')
    for parent in library.iter('Item'):
        for surface in parent.findall('Item[@class="SurfaceAppearance"]'):
            if surface.findtext('Properties/Content[@name="TexturePackContent"]/uri'):
                continue
            if parent.get('class')=='MeshPart':
                tex=parent.find('Properties/Content[@name="TextureContent"]')
                uri=surface.findtext('Properties/Content[@name="ColorMapContent"]/uri')
                if tex is not None and uri:
                    for child in list(tex): tex.remove(child)
                    ET.SubElement(tex,'uri').text=uri
            parent.remove(surface)

def check_clearance(n,skin):
    # Check the actual triangles, including interiors, against the circular
    # walk, the two crossing walks and the three existing bench footprints.
    p=np.array([v for v,c in skin.points])
    if n=='Eaves':
        assert np.abs(p[:,[0,2]]).min()>41, 'ice in the flight lane'
    if n not in ('Banks','Glaze'):return
    a,b,c=p[skin.faces].transpose(1,0,2)
    samples=np.vstack([a,b,c,(a+b+c)/3,(a+b)/2,(b+c)/2,(c+a)/2])
    xz=samples[samples[:,1]>.6][:,[0,2]]-[-215,225]
    radius=np.linalg.norm(xz,axis=1)
    assert radius.min()>24 and radius.max()<122
    assert np.abs(xz).min()>2.5 and np.abs(radius-55.8).min()>2.5
    for bench in [[44.5,44.5],[-44.5,44.5],[-44.5,-44.5]]:
        assert np.linalg.norm(xz-bench,axis=1).min()>5.4

def main():
    assert WORK.name=='science-lab' and SOURCE!=OUT and OUT.parent.exists()
    asset=ET.Element('roblox',version='4')
    script=add(asset,'LocalScript','SnowStudy')
    ET.SubElement(script.find('Properties'),'ProtectedString',name='Source').text=(HERE/'SnowStudy.luau').read_text('utf8')
    doc=ET.parse(SOURCE)
    validate_city(doc)
    room=doc.find('Item[@class="Workspace"]')
    city=next(it for it in room.iter('Item') if name(it)=='CityToys')
    count=0
    # Reuse the bell tower's ice. The client instances one shared asset.
    def cluster(s):
        for j,(x,z,h,r) in enumerate([(-7,0,9,2.7),(-4,1,14,2.5),(0,-.4,21,4),(4,0,11,2.5),(7,-1,15,2.4)]):
            spire(s,x,z,0,r,h,j)
    batches=[('IceCluster',cluster)]+layers+[('Dusting',lambda s:dusting(s,city))]
    pieces=[]
    for n,build in batches:
        s=Skin()
        build(s)
        check_clearance(n,s)
        pieces.append((n,s))
    from winter import classroom
    pieces.extend(classroom(room,city))
    for n,s in pieces:
        raw=s.pack()
        folder=add(script,'Folder',n)
        for i in range(0,len(raw),60000):add(folder,'StringValue',n+str(i//60000+1),raw[i:i+60000])
        count+=len(s.faces)
        print(n,len(s.points),len(s.faces))
    print(count,'triangles across',len(pieces),'parts')
    preview_swatches(doc)
    parent=doc.find('Item[@class="StarterPlayer"]/Item[@class="StarterPlayerScripts"]')
    assert not any(name(it)=='SnowStudy' for it in parent)
    parent.append(script)
    from warmth import install
    install(doc,parent,add,name)
    stage=OUT.with_suffix('.building')
    doc.write(stage,encoding='utf-8')
    ET.ElementTree(asset).write(OUT.parent/'SnowStudy.rbxmx',encoding='utf-8')
    # A staged file can be checked while the existing preview is open.
    if OUT.with_suffix('.rbxlx.lock').exists():
        print('Staged',stage)
    else:
        stage.replace(OUT)
        print('Ready',OUT)

if __name__=='__main__':main()
