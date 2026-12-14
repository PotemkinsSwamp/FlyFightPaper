"""Bake a removable winter finish for the local Classroom City rehearsal."""
from pathlib import Path
from math import sin, cos, pi, hypot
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

def park(s):
    # The ring path spans radii 53.3 to 58.3. Benches sit at 63, bushes 81.
    for quadrant in range(4):
        for outer in (False,True):
            rows=[[] for _ in range(9)]
            # Different windswept ends on each quarter, leaving snow-free
            # room for the translucent ice. Never bridge a path.
            left,right=[(.42,1.40),(.16,1.16),(.26,1.45),(.46,1.32)][quadrant]
            if outer: left,right=[(.08,1.46),(.19,1.49),(.094,1.19),(.38,1.47)][quadrant]
            for i in range(27):
                t=i/26
                angle=quadrant*pi/2+left+(right-left)*t
                phase=quadrant*3.9+outer
                nib=sin(15*t+phase)+.42*cos(34*t+phase)+.22*sin(58*t)
                fall=max(.0,sin(pi*t))**.32
                # Cut around each bench and keep drift crests off tree trunks.
                if outer:
                    side=abs(angle-quadrant*pi/2-pi/4)
                    near=60+10*max(0,1-max(0,side-.115)*7) if quadrant!=3 else 60
                else:
                    near=25+2.3*(1+sin(13*t+phase))
                far=78.2 if outer else 52.4
                mid=(near+far)/2+1.45*nib
                thick=(far-near)/2*fall*(.91+.12*nib)
                thick*=1-.32*max(0,cos(14*t+phase))**2
                if outer and quadrant==3: thick*=.82
                h=(2.32 if outer else 1.88)*(.80+.13*nib)*fall
                for j,(frac,rise,c) in enumerate([(-1,-.16,0),(-.96,.29,1),(-.78,.76,3),(-.39,.97,4),(0,.78,3),(.48,.96,4),(.88,.53,3),(.99,.23,2),(1,-.18,0)]):
                    r=mid+frac*max(.3,min(thick,mid-near,far-mid))
                    y=.6+rise*h+.084*sin(i*1.2+j*.4)
                    if j in (0,8) or i in (0,26):y=.48
                    rows[j].append(s.point((-215+r*cos(angle),y,225+r*sin(angle)),color(SNOW,c+.31*nib)))
            # Round small sawteeth in plan, without lifting the buried seam.
            for row in rows:
                centres=np.array([s.points[k][0] for k in row])
                for _ in range(3):
                    centres[1:-1]=centres[1:-1]*.5+.25*(centres[2:]+centres[:-2])
                for idx,(x,_,z) in zip(row,centres):
                    (_,y,_),c=s.points[idx]
                    s.points[idx]=((x,y,z),c)
            for a,b in zip(rows,rows[1:]): s.strip(a,b)
        # Soft heaps collect at the outer rim of each lawn.
        for k in range(6):
            az=quadrant*pi/2+(.27,.69,1.04,1.39,.18,1.37)[k]+.045*sin(2*k+quadrant)
            dist=[81,82,83,81,66,46][k]
            x,z=-215+dist*cos(az),225+dist*sin(az)
            size=.76+.26*sin(13.2*k+quadrant*2.5)
            if k>=4: size*=.65
            def pad(a,f,dy,tone):
                r=f*size*(1+.11*cos(3*a+az)+.048*sin(5*a))
                dx,dz=5.8*r*cos(a),8.4*r*sin(a)
                return (x+dx*cos(az)-dz*sin(az),.6+dy*size, z+dx*sin(az)+dz*cos(az)),color(SNOW,tone)
            radial(s,[(.01,1.94,4),(.56,1.54,3),(.88,.69,2),(1,-.14,0)],pad,14)

def glaze(s):
    for q in range(4):
        a0=q*pi/2+[.295,1.29,.23,.32][q]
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
    assert radius.min()>24 and radius.max()<90
    assert np.abs(xz).min()>2.5 and np.abs(radius-55.8).min()>2.5
    for bench in [[44.5,44.5],[-44.5,44.5],[-44.5,-44.5]]:
        assert np.linalg.norm(xz-bench,axis=1).min()>5.4

def main():
    assert WORK.name=='science-lab' and SOURCE!=OUT and OUT.parent.exists()
    asset=ET.Element('roblox',version='4')
    script=add(asset,'LocalScript','SnowStudy')
    ET.SubElement(script.find('Properties'),'ProtectedString',name='Source').text=(HERE/'SnowStudy.luau').read_text('utf8')
    count=0
    for n,build in layers:
        s=Skin()
        build(s)
        check_clearance(n,s)
        raw=s.pack()
        folder=add(script,'Folder',n)
        for i in range(0,len(raw),60000):add(folder,'StringValue',n+str(i//60000+1),raw[i:i+60000])
        count+=len(s.faces)
        print(n,len(s.points),len(s.faces))
    print(count,'triangles across',len(layers),'parts')
    doc=ET.parse(SOURCE)
    validate_city(doc)
    preview_swatches(doc)
    parent=doc.find('Item[@class="StarterPlayer"]/Item[@class="StarterPlayerScripts"]')
    assert not any(name(it)=='SnowStudy' for it in parent)
    parent.append(script)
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
