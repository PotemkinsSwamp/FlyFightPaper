"""Event Horizon. Bake the approved plan, underside and profile onto native Roblox meshes."""
from pathlib import Path
from collections import defaultdict
from math import pi, sin, cos
import hashlib, json, runpy
import cv2
import numpy as np
from shapely import Polygon, constrained_delaunay_triangles

root=Path(__file__).resolve().parent
spec=json.loads((root/'map.json').read_text())
out=root.parents[3]/'Vault'/'Supernova'/'Art'
export=runpy.run_path(str(root.parent/'checkmate/build.py'))['export']
def unit(x):
    return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1e-9)
parts=defaultdict(list)
span=spec['wing']['starboard_s_x'][1][1]
growth=spec['growth']
station=growth['station']
scale=1057/16.83
lateral=893/(2*span)

# One shared UV atlas. The plan and belly use the same folded outline.
# Reserve the last 200 columns for a spherical highlight, fins and spectral ramps.
def atlas():
    tex=np.zeros((1024,1024,3),np.uint8)
    top=cv2.imread(str(root/'elevations.png'))
    low=cv2.imread(str(root/'underside.png'))
    def sample(mat,u,v):
        return cv2.remap(mat,u.astype('f'),v.astype('f'),cv2.INTER_CUBIC)
    paint=runpy.run_path(str(root/'finish.py'))
    for rev in [0,1]:
        y,x=np.mgrid[:512,:810]
        z=(x-13)/55
        a=(y-15)/64
        # Walk across the corresponding chord on each drawing. Keep the
        # painted perimeter just beyond the cut edge, including at the tip.
        edge=np.interp(z,[0,3.25,14.14],[0,.8,span])
        zcap=np.interp(a,[0,.8,1.65,span],[14.14,14.14,13.48,14.14])
        if rev:
            wz=np.minimum(z,zcap)
            wz*=np.interp(a,[.6,1.65,span],[1050/14.14,1000/13.48,1032/14.14])
            width=np.interp(wz,[0,115,300,477,700,1035],[0,30,96,180,310,526])
            fill=sample(low,626-width*np.clip(a/np.maximum(.05,edge),0,.982),31+wz)
        else:
            fill=paint['deck']((x-10)/47,(y-15)/64)
        tex[512*rev:512*(rev+1),:810]=fill
    paint['trim'](tex)
    y,x=np.mgrid[:196,:200]
    nx=(x-100)/96; ny=(y-98)/94
    r=np.hypot(nx,ny)
    edge=np.clip(r,0,1)**10
    glint=np.exp(-((nx+.43)**2/.027+(ny-.55)**2/.02))
    tex[200:396,816:1016]=np.minimum(255,[13,2,6]+edge[...,None]*[126,13,57]+glint[...,None]*[255,205,255])
    for i,(p,q) in enumerate([
            ('18073b','581ce1'),('360990','f7ceff'),('4f39cd','d37bff'),
            ('ff39db','21ceff'),('ffe6fd','dcffff'),('a113e3','1736ff'),
            ('140526','05010b')]):
        rgb=lambda h: np.array(list(bytes.fromhex(h))[::-1])
        tex[400+i*64:464+i*64,816:1016]=np.linspace(rgb(p),rgb(q),200)
    # Centre fold across the whole keel, including the taper aft of the wings.
    y,x=np.mgrid[:70,:604]
    # Extend an uninterrupted nose ridge aft. Avoid sampling the fixed
    # disk or the swept fins into the centre of the hull.
    ridge=np.interp(x,[0,118,250,360,495,603],[94,297,530,581,524,446])
    # Metallic longitudinal flutes. Preserve the violet shadow between
    # the folds, with a fine moving reflection from the material.
    v=y/61
    hue=sample(top,ridge,498.5-y*.90)
    shine=np.exp(-((v-.255-.045*np.sin(x/79))/.065)**2)
    glint=np.exp(-((v-.262-.045*np.sin(x/79))/.018)**2)
    edge=np.exp(-((v-.79)/.11)**2)
    tex[428:498,:604]=np.clip(hue*.22+[22,3,11]+shine[...,None]*[176,53,84]+
        glint[...,None]*[180,145,155]+edge[...,None]*[86,15,51]+paint['spine'](x,v),0,255)
    tex[949:1019,:604]=sample(low,626-y*1.1,33+x*1114/603)
    # Directional bands with a hot inner filament and coloured outer falloff.
    y,x=np.mgrid[:162,:200]
    t=y/162
    angle=(x-3)/193*2*pi
    spiral=angle-6.4*t
    bright=.61+.14*np.cos(spiral*3)+.17*np.sin(38*t+2*angle)
    a=(.5+.5*np.cos(angle-.23*np.sin(spiral)))[...,None]
    ramp=(1-a)*[236,4,255]+a*[255,199,4]
    flare=.94*np.exp(-((t-.44-.045*np.sin(spiral*2))/.045)**2)
    flare+=np.exp(-((t-.92)/.018)**2)+.7*np.exp(-((t-.14)/.027)**2)
    flare+=np.clip(np.sin(spiral*2),0,1)**10*.83
    tex[854:1016,816:1016]=np.clip(ramp*bright[...,None]+flare[...,None]*200,0,255)
    assert cv2.imwrite(str(out/'Spectrum.png'),tex)
    # One seamless specular pass, native texture scroll along the two
    # painted paths on each wing. Transparent beyond the edge of the foil.
    y,x=np.mgrid[-1:1:64j,0:1:512j]
    flare=np.exp(-((x-.68)/.035)**2)
    run=np.exp(-((x-.64)/np.where(x<.64,.265,.062))**2)
    opacity=run*(.53*np.exp(-5*y*y)+.82*np.exp(-140*y*y))
    opacity+=flare*np.exp(-2.85*y*y)+.68*np.exp(-((x-.68)/.007)**2-1.5*y*y)
    opacity+=.60*np.exp(-((y-.28)/.065)**2-((x-.35)/.117)**2)
    white=np.full_like(x,255)
    rgba=np.dstack([white,white,white,np.clip(opacity*255,0,255)]).astype('uint8')
    assert cv2.imwrite(str(out/'Glint.png'),rgba)

def uv(p,mat,n):
    x,h,z=p
    if mat=='plan':return (10+47*z,15+64*abs(x))
    if mat=='belly':
        return (13+55*min(13.45 if abs(x)<2.02 else 14.14,z),527+64*abs(x))
    if mat in ('keel','spine'):
        return (3+597*z/16.83,(951 if mat=='keel' else 430)+abs(x)*58)
    if isinstance(mat,tuple) and mat[0]=='lens':
        angle=np.arctan2(z-station,x)%(2*pi)
        if angle<.01 and mat[1]>.75:angle=2*pi
        return (819+193*angle/(2*pi),857+154*np.clip((np.hypot(x,z-station)-.7)/1.11,0,1))
    if mat=='core':
        return (916+96*n[0],298+94*n[1])
    if mat==7:mat=4
    line,t=mat if isinstance(mat,tuple) else (mat,.5+.49*x/(1.36 if mat in (3,4,5) else span))
    return (817+197*np.clip(t,0,1),432+line*64)

def face(name,points,mat,normal,coords=None):
    p=np.asarray(points,float)
    n=np.broadcast_to(normal,p.shape)
    for tri in [(0,1,2)]+([(0,2,3)] if len(p)==4 else []):
        a,b,c=p[list(tri)]
        cross=np.cross(b-a,c-a)
        assert np.linalg.norm(cross)>1e-9,(name,p)
        if np.dot(cross,n[list(tri)].mean(0))<0:tri=tri[::-1]
        parts[name].append([(p[i],unit(n[i]),np.array(coords[i] if coords else uv(p[i],mat,n[i]))/1024) for i in tri])

def strip(name,bottom,top,mat,axis):
    for i in range(len(top)):
        quad=np.array([bottom[i-1],bottom[i],top[i],top[i-1]])
        n=np.cross(quad[1]-quad[0],quad[3]-quad[0])
        if np.dot(n,axis(i,quad))<0:n=-n
        face(name,quad,mat(i),unit(n))

def panel(name,outline,point,width,top,bottom,side):
    poly=Polygon(outline)
    assert poly.is_valid and poly.exterior.is_ccw
    caps=constrained_delaunay_triangles(poly)
    for level,mat in [(0,bottom),(width,top)]:
        for triangle in caps.geoms:
            q=[point(x,z,level) for x,z in list(triangle.exterior.coords)[:-1]]
            face(name,q,mat,[0,1 if level else -1,0])
    levels=[0,width*.72,width]
    def row(h):return [point(x,z,h) for x,z in outline]
    def outward(i,q):
        x,z=np.subtract(outline[i],outline[i-1])
        return np.subtract(point(2+z,8-x,0),point(2,8,0))
    for i in range(2):strip(name,row(levels[i]),row(levels[i+1]),lambda j:side[i],outward)

def wing(d):
    def point(x,z,h):return (d*x,-.51*(x-.8)/(span-.8)+h,z)
    # Turn from the trailing edge into a long, curved wing root. Its
    # inner seam is buried in the keel from nose to nozzle.
    shape=[(.72,3.25),(.8,3.25),(span,14.14)]
    for t in np.linspace(0,1,17):
        a=1-t
        x=2.01*a**3+3*1.31*t*a*a+3*1.15*t*t*a+.415*t**3
        z=13.54*a**3+3*13.46*t*a*a+3*14.88*t*t*a+16.47*t**3
        shape.append((x,z))
    shape.extend([(.20,16.47),(.52,13.4)])
    if not Polygon(shape).exterior.is_ccw:shape.reverse()
    panel('body',shape,point,.17,'plan','belly',[5,3])
    # Curved gills have real thickness. Follow the two arcs of each outline
    # rather than extruding the small stair steps of the reference paint.
    for i,ctrl in enumerate([
        [(589,310),(704,314),(755,395),(785,326),(677,260)],
        [(701,246),(800,280),(816,363),(866,273),(772,202)],
        [(798,189),(881,234),(879,317),(939,227),(872,143)]]):
        # Sweep a raised rib from the printed leading edge into the deck.
        # All four edges dip below the wing. No vertical wall or flat lid.
        A,B,T,D,E=np.array(ctrl,float)
        def section(u,t,h):
            v=1-t
            p=v*v*A+2*v*t*B+t*t*T
            q=v*v*E+2*v*t*D+t*t*T
            px,py=p+(q-p)*u
            return point((498.5-py)/lateral,(px-94)/scale,.17+h)
        spans=[0,.11,.28,.47,.66,.86,1.]
        times=[0,.12,.27,.45,.62,.77,.89,.976]
        grid=[]
        for t in times:
            amp=.166*np.sin(pi*t/.976)**1.2
            row=[section(u,t,amp*np.sin(pi*u)**1.24-.008) for u in spans]
            grid.append(row)
        grid=np.array(grid)
        normals=unit(np.cross(np.gradient(grid,axis=1),np.gradient(grid,axis=0)))
        if normals[3,3,1]<0:normals*=-1
        for j in range(len(times)-1):
            for k in range(len(spans)-1):
                quad=[(j,k),(j+1,k),(j+1,k+1),(j,k+1)]
                texcoords=[(11+281*spans[c],217+197*times[r]) for r,c in quad]
                face('body',[grid[rc] for rc in quad],0,[normals[rc] for rc in quad],texcoords)
        # Close the hidden underside, respecting every boundary edge.
        for j in range(1,len(times)-2):
            face('body',[grid[j,0],grid[j,-1],grid[j+1,-1],grid[j+1,0]],0,[0,-1,0])
        for j,m in [(0,1),(-1,-2)]:
            for k in range(len(spans)-1):
                face('body',[grid[j,k],grid[j,k+1],grid[m,0]],0,[0,-1,0])
            face('body',[grid[m,0],grid[j,-1],grid[m,-1]],0,[0,-1,0])
        # Only the central filament ignites. Keep the pearl flanks visible.
        name='Plate'+str(2*i+(1 if d<0 else 2))
        for j in range(len(times)-1):
            def line(m):
                return [grid[m,k]+[0,(-.010 if k!=3 else .021),0] for k in (2,3,4)]
            a,b=line(j),line(j+1)
            for k in range(2):
                coords=[(11+281*spans[c],217+197*times[r]) for r,c in
                        [(j,k+2),(j+1,k+2),(j+1,k+3),(j,k+3)]]
                face(name,[a[k],b[k],b[k+1],a[k+1]],0,[0,1,0],coords)
            # Triangular underside, with the ends rounded back into the wing.
            face(name,[a[0],a[2],b[2],b[0]],0,[0,-1,0])
        for j,other in [(0,1),(-1,-2)]:
            row=line(j)
            n=np.cross(row[1]-row[0],row[2]-row[0])
            if np.dot(n,row[1]-line(other)[1])<0:n=-n
            face(name,row,2,unit(n))

def fin(d):
    # A belled root section, swept back into the exhaust shoulder. The
    # reflected edge becomes a fine knife edge as the section rises.
    levels=[(0,.061,.26),(.05,.166,.213),(.112,.262,.128),
            (.21,.425,.074),(.38,.68,.051),(.78,1.2,.041),(1,1.48,.024)]
    def point(i,u,r):
        v,y,w=levels[i]
        h=y+.42*u*v
        z=13.8+1.45*u+v*(.84+.26*u)
        x=.56+.228*u+v*(.37+.542*u)
        return [d*(x+r*w*(1-.59*u*(1-v))),h,z]
    # Lenticular sections join at the leading and trailing edges.
    section=[(0,0),(.07,.58),(.31,1),(.78,.72),(.97,.27),(1,0),
             (.97,-.27),(.78,-.72),(.31,-1),(.07,-.58)]
    rings=np.array([[point(i,u,r) for u,r in section] for i in range(len(levels))])
    normal=unit(np.cross(np.roll(rings,-1,axis=1)-np.roll(rings,1,axis=1),np.gradient(rings,axis=0)))
    if normal[3,2,0]*d<0:normal*=-1
    for i in range(len(rings)-1):
        for j in range(len(section)):
            at=[(i,j-1),(i,j),(i+1,j),(i+1,j-1)]
            coords=[(819+193*section[c][0],3+188*levels[r][0]) for r,c in at]
            face('body',[rings[rc] for rc in at],0,[normal[rc] for rc in at],coords)
    for row,sign in [(rings[0],-1),(rings[-1],1)]:
        for j in range(len(row)):
            face('body',[row[j-1],row[j],row.mean(0)],4 if sign>0 else 0,[0,sign,0])

def hull():
    # A loft from one fine nose to a circular nozzle. Continuous normals
    # across stations, two ridges at the front and a round fairing aft.
    stations=[(0,.009,.004,-.003,0),(1.4,.35,.109,-.12,0),(3.25,.81,.19,-.27,0),
              (5.8,.955,.24,-.43,0),(8.1,.971,.27,-.51,0),(9.91,.95,.25,-.56,0),
              (11.7,.92,.26,-.62,.08),(12.95,.858,.30,-.61,.28),(13.8,.79,.374,-.60,.56),
              (14.48,.698,.408,-.57,.78),(15.26,.596,.40,-.555,1),
              (15.86,.531,.369,-.57,1),(16.44,.479,.347,-.567,1),(16.49,.473,.346,-.566,1)]
    rows=[]
    count=24
    for z,w,y,b,q in stations:
        row=[]
        for i in range(count):
            a=2*pi*i/count
            side=sin(a)
            x=abs(side)
            top=np.interp(x,[0,.259,.5,.707,.866,.966,1],[.47,1,.92,.74,.55,.23,0])
            h=y*top if cos(a)>0 else b*cos(a)**2
            h=h*(1-q)+q*(y+b+(y-b)*cos(a))*.5
            row.append((side*w,h,z))
        rows.append(row)
    rows=np.array(rows)
    n=-unit(np.cross(np.roll(rows,-1,axis=1)-np.roll(rows,1,axis=1),np.gradient(rows,axis=0)))
    for j in range(len(rows)-1):
        for i in range(count):
            at=[(j,i-1),(j,i),(j+1,i),(j+1,i-1)]
            mat='spine' if i in (0,1,2,3,4,5,6,19,20,21,22,23) else 'keel'
            face('body',[rows[k] for k in at],mat,[n[k] for k in at])
    for row,sign in [(rows[0],-1),(rows[-1],1)]:
        for i,p in enumerate(row):face('body',[row[i-1],p,(0,0,p[2])],0,[0,0,sign])
    for d in (-1,1):
        wing(d)
        fin(d)
    # Recess the exhaust into the tapered collar instead of capping the
    # silhouette with a separate cylindrical tube.
    revolve('body',[(.454,16.39),(.49,16.43),(.475,16.48),(.408,16.79),
                    (.397,16.83),(.35,16.83),(.34,16.77),(.37,16.50)],
             [2,4,1,2,4,5,6,0],32,True)
    for j in range(32):
        points=[(.365*cos(a),-.11+.365*sin(a),16.61) for a in (j*pi/16,((j+1)%32)*pi/16)]
        face('Jet',[(0,-.11,16.62),*points],5,[0,0,1])
        face('Jet',[(0,-.11,16.585),*points],6,[0,0,-1])

def revolve(name,profile,colors,count,tail=False):
    for i,(r,h) in enumerate(profile):
        r2,h2=profile[(i+1)%len(profile)]
        def turn(a,b,c):
            return (a*cos(c),-.11+a*sin(c),b) if tail else (a*cos(c),b,station+a*sin(c))
        for j in range(count):
            u,v=2*pi*j/count,2*pi*(j+1)/count
            pts=[turn(r,h,u),turn(r,h,v),turn(r2,h2,v),turn(r2,h2,u)]
            def normal(t):
                return np.subtract(turn(h2-h,r-r2,t),turn(0,0,0))
            mat=('lens',j/count) if colors[i]=='lens' else colors[i]
            face(name,pts,mat,[normal(u),normal(v),normal(v),normal(u)])

def lens():
    # Two concentric solids. The central band grows with the sphere so the
    # aperture stays circular as the outer band reaches its travel limit.
    y=growth['ring_h'][0]
    for name,r,R in [('Iris',.7,1.04),('Disk',1.01,1.81)]:
        if name=='Iris':
            profile=[(r,-.026),(R,-.026),(R,.026),(r,.026)]
            colors=['lens',4,'lens',5]
        else:
            profile=[(r,-.035),(R,-.025),(R,.02),(1.76,.033),(1.6,.034),
                     (1.39,.034),(1.16,.033),(r,.035)]
            colors=['lens',3,4,'lens','lens','lens','lens','lens']
        revolve(name,[(a,y+b) for a,b in profile],colors,56)
    # Round portal crest, visible across the top of the black sphere.
    rows=[]
    for t in np.linspace(0,pi,33):
        rows.append([(r*cos(t),.55+r*sin(t),station+z) for r,z in
                     [(.715,-.055),(.94,-.045),(.94,.04),(.895,.07),(.84,.07),
                      (.81,.08),(.76,.07),(.715,.055)]])
    for i,(a,b) in enumerate(zip(rows,rows[1:])):
        center=(np.mean(a,0)+np.mean(b,0))/2
        strip('Arc',a,b,lambda j:[3,3,3,4,5,3,4,5][j],lambda j,q:q.mean(0)-center)
    for row in (rows[0],rows[-1]):
        for i in range(len(row)):face('Arc',[row[i-1],row[i],np.mean(row,0)],5,[0,-1,0])
    # Per-vertex normals keep the singularity smooth, even at close range.
    for i in range(16):
        for j in range(32):
            def sphere(t,u):
                if t==16:return (0,-1,0)
                a,b=pi*t/16,2*pi*(u%32)/32
                return (sin(a)*cos(b),cos(a),sin(a)*sin(b))
            n=[sphere(i,j),sphere(i+1,j),sphere(i+1,j+1),sphere(i,j+1)]
            if i==0:n.pop()
            if i==15:n.pop(1)
            face('Core',np.array(n)*.72+[0,.55,station],'core',n)

def assemble():
    parts.clear()
    out.mkdir(parents=True,exist_ok=True)
    atlas()
    hull()
    lens()
    pieces={name:export(name,faces,out) for name,faces in parts.items()}
    count=sum(d['triangles'] for d in pieces.values())
    assert count<=6000,count
    key=hashlib.sha256()
    for n in sorted([name+'.mesh' for name in pieces]+['Spectrum.png','Glint.png']):
        key.update((out/n).read_bytes())
    data=dict(pieces=pieces,folder=key.hexdigest()[:12])
    (out/'model.json').write_text(json.dumps(data,indent=2))
    print('Triangles',count,'in',len(pieces),'MeshParts')
    return data

def template():
    data=assemble()
    uri='rbxasset://textures/event_horizon_flighttest/'+data['folder']+'/'
    def props(keys,values):
        return ''.join('<%s>%.8g</%s>'%(a,v,a) for a,v in zip(keys,values))
    def content(key,file):
        return f'<Content name="{key}Content"><uri>{uri+file}</uri></Content>'
    result=[]
    for name,piece in data['pieces'].items():
        xyz=props('XYZ',piece['size'])
        cf=props('XYZ',piece['center'])+props(['R%d%d'%(i,j) for i in range(3) for j in range(3)],np.eye(3).flatten())
        beam=''
        if name=='body':
            beam=('<Item class="Beam" referent="NovaGlint"><Properties><string name="Name">FoilGlint</string>'
                  '<bool name="Enabled">false</bool><Content name="Texture"><url>'+uri+'Glint.png</url></Content></Properties></Item>')
        result.append(f'<Item class="MeshPart" referent="NovaPart{name}"><Properties>'
            f'<string name="Name">{name}</string><CoordinateFrame name="CFrame">{cf}</CoordinateFrame>'
            f'<Vector3 name="size">{xyz}</Vector3><Vector3 name="InitialSize">{xyz}</Vector3>'
            '<Color3uint8 name="Color3uint8">4294967295</Color3uint8><token name="Material">272</token>'
            '<bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
            '<bool name="CanTouch">false</bool><bool name="CanQuery">false</bool>'
            '<bool name="Massless">true</bool><token name="CollisionFidelity">1</token>'
            +content('Mesh',name+'.mesh')+content('Texture','Spectrum.png')+'</Properties>'
            +beam+'</Item>')
    return ''.join(result)

if __name__=='__main__':
    import argparse,shutil
    cli=argparse.ArgumentParser()
    cli.add_argument('--studio',type=Path,help='Local Studio executable for a FlightTest preview')
    args=cli.parse_args()
    data=assemble()
    if args.studio:
        binary=args.studio.resolve(strict=True)
        assert binary.name.lower()=='robloxstudiobeta.exe'
        folder=binary.parent/'content/textures/event_horizon_flighttest'/data['folder']
        folder.mkdir(exist_ok=True,parents=True)
        for fn in [p+'.mesh' for p in data['pieces']]+['Spectrum.png','Glint.png']:
            target=folder/fn
            if target.exists():
                assert target.read_bytes()==(out/fn).read_bytes(),fn
            else:
                shutil.copyfile(out/fn,target)
        print('Staged',folder)
