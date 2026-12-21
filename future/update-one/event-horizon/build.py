"""Event Horizon, metal and pearl finish. Studs: x across, y up, z aft from tip."""
from collections import defaultdict
from math import cos, pi, sin
from pathlib import Path
import hashlib
import json
import runpy

import numpy as np
from shapely import Polygon, constrained_delaunay_triangles, is_valid_reason

root=Path(__file__).resolve().parent
spec=json.loads((root/'map.json').read_text())
out=root.parents[3]/'Vault'/'Supernova'/'Art'
export=runpy.run_path(str(root.parent/'checkmate/build.py'))['export']
span=spec['wing']['starboard_s_x'][1][1]
growth=spec['growth']
station=growth['station']
slope=.51/(span-.8)
paint=runpy.run_path(str(root/'finish.py'))

def unit(v):
    return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-12)

def key(v):
    return tuple(round(float(a),7) for a in v)

class Shell:
    """Stitch patch edges, orient once, then split normals only at designed folds."""
    def __init__(self):
        self.verts={}
        self.faces=[]
        self.groups=[]
        self.params={}

    def map(self,p,uv):
        self.params[key(p)]=uv

    def face(self,group,*corners):
        ids=[]
        for p in corners:
            i=self.verts.setdefault(key(p),len(self.verts))
            if i not in ids:ids.append(i)
        if len(ids)<3:return
        for j in range(1,len(ids)-1):
            self.faces.append((ids[0],ids[j],ids[j+1]))
            self.groups.append(group)

    def join(self,group,a,b,loop=True):
        assert len(a)==len(b)
        for j in range(0 if loop else 1,len(a)):
            name=group(j) if callable(group) else group
            self.face(name,a[j-1],a[j],b[j],b[j-1])

    def cap(self,group,row,p):
        for i,v in enumerate(row):self.face(group,v,row[i-1],p)

    def finish(self,name):
        coords=np.array(list(self.verts))
        edges=defaultdict(list)
        for i,row in enumerate(self.faces):
            for a,b in zip(row,row[1:]+row[:1]):
                edges[min(a,b),max(a,b)].append((i,1 if b>a else -1))
        graph=defaultdict(list)
        for edge,pair in edges.items():
            assert len(pair)==2,(name,coords[list(edge)],len(pair))
            (i,a),(j,b)=pair
            graph[i].append((j,-a*b))
            graph[j].append((i,-a*b))
        winding={0:1}
        pending=[0]
        while pending:
            i=pending.pop()
            for j,sign in graph[i]:
                expected=winding[i]*sign
                if j not in winding:
                    winding[j]=expected
                    pending.append(j)
                assert winding[j]==expected
        assert len(winding)==len(self.faces),name
        idx=np.array([f if winding[i]==1 else f[::-1] for i,f in enumerate(self.faces)])
        a,b,c=coords[idx].transpose(1,0,2)
        if np.sum(np.cross(b-a,c-a)*a)<0:idx=idx[:,::-1]
        tris=coords[idx]
        a,b,c=tris.transpose(1,0,2)
        cross=np.cross(b-a,c-a)
        assert np.min(np.linalg.norm(cross,axis=1))>1e-8,name
        ns=unit(cross)
        smooth=defaultdict(lambda:np.zeros(3))
        # Angle weighting avoids bright fans over long, thin deck triangles.
        for j in range(3):
            u=unit(tris[:,j-1]-tris[:,j])
            v=unit(tris[:,(j+1)%3]-tris[:,j])
            weight=np.arccos(np.clip((u*v).sum(1),-1,1))
            for i,corner in enumerate(idx[:,j]):
                smooth[corner,self.groups[i]]+=ns[i]*weight[i]
        stream=[]
        for i,row in enumerate(idx):
            vertices=[]
            wrap=name in ('Iris','Disk') and np.mean(coords[row,2])<station
            for corner in row:
                p=coords[corner]
                normal=unit(smooth[corner,self.groups[i]])
                if normal@ns[i]<.32:normal=ns[i]
                uv=paint['coords'](name,self.groups[i],p,normal,self.params.get(tuple(p)),wrap)
                vertices.append((p,normal,uv))
            stream.append(vertices)
        return export(name,stream,out)

def floor(x):
    return -slope*(x-.8)

def deck(d,x,z,h=0):
    return (d*x,.17+floor(x)+h,z)

def curved(a,b,c,t):
    return (1-t)**2*a+2*(1-t)*t*b+t*t*c

def surface(mesh,d,outline,holes,top):
    poly=Polygon(outline,holes)
    assert poly.is_valid,is_valid_reason(poly)
    for f in constrained_delaunay_triangles(poly).geoms:
        points=[deck(d,x,z,0 if top else -.17) for x,z in list(f.exterior.coords)[:-1]]
        mesh.face(('deck' if top else 'under',d),*points)

# The two boundaries meet at the inboard tip. A broad outer lip sweeps
# into a longer, shallower inner ramp. No perimeter sits over another face.
CRESCENTS=[
    [(589,310),(704,314),(755,395),(785,326),(677,260)],
    [(701,246),(800,280),(816,363),(866,273),(772,202)],
    [(798,189),(881,234),(879,317),(939,227),(872,143)]]

def crescent(mesh,d,index):
    A,B,T,D,E=np.array(CRESCENTS[index],float)
    def xy(u,t):
        front=curved(A,B,T,t)
        rear=curved(E,D,T,t)
        px,py=front+(rear-front)*u
        return ((498.5-py)*span/446.5,(px-94)*16.83/1057)
    # A shallow fillet rises into a bevel and then into the cambered face.
    # The sharp tip falls back into the wing instead of hanging above it.
    times=np.array([0,.10,.24,.40,.57,.73,.87,.965])
    last=None
    for layer,(pad,begin,end,height) in enumerate([
            (0,0,.984,0),(.029,.023,.966,.021),(.058,.059,.935,.14),
            (.095,.099,.875,.198)]):
        ts=begin+times/.965*(end-begin)
        pairs=[(pad,t) for t in ts]+[(1-pad,t) for t in ts[::-1]]
        contour=[xy(u,t) for u,t in pairs]
        row=[deck(d,x,z,height*(1.085-.36*t*t-.095*u)) for (x,z),(u,t) in zip(contour,pairs)]
        for point,st in zip(row,pairs):mesh.map(point,st)
        if last is None:
            boundary=contour
        else:
            mesh.join(('crescent',d,index,layer),last,row)
        last=row
    for j in range(len(ts)-1):
        mesh.face(('crown',d,index),row[j],row[j+1],row[-2-j],row[-1-j])
    return boundary

def shoulder(mesh,d):
    # The long pearl stroke in plan is a real folded shoulder here.
    path=[(4.02,.947,.061),(4.78,1.09,.164),(5.84,1.29,.226),
          (6.85,1.50,.31),(7.81,1.62,.413),(8.58,1.63,.42),
          (9.26,1.484,.344),(9.91,1.256,.246),(10.56,1.058,.187),
          (11.12,1.016,.178),(11.67,1.094,.208),(12.18,1.278,.242),
          (12.64,1.61,.267),(13.02,2.032,.217),(13.31,2.73,.071)]
    ring=[]
    last=None
    for j,(z,x,w) in enumerate(path):
        lift=.109*sin(pi*j/(len(path)-1))**.65
        section=[deck(d,x+u*w,z,lift*h) for u,h in [(-1,0),(-.70,.78),(.26,1),(.73,.67),(1,0)]]
        for point,u in zip(section,[0,.15,.63,.865,1]):mesh.map(point,(u,(z-4.02)/9.29))
        if last:
            mesh.join(lambda i:('shoulder',d,i==1 or i==4),last,section,False)
        ring.append([(abs(p[0]),p[2]) for p in section])
        last=section
    return ring[0]+[r[-1] for r in ring[1:-1]]+ring[-1][::-1]+[r[0] for r in ring[-2:0:-1]]

def sail(mesh,d):
    # A lenticular root is a hole in the deck. The first three sections
    # roll smoothly from horizontal into the outward-swept vertical blade.
    shape=[(0,0),(.065,.62),(.29,1),(.67,.93),(.91,.56),(1,0),
           (.91,-.56),(.67,-.93),(.29,-1),(.065,-.62)]
    base=[]
    last=None
    for j,(t,depth) in enumerate([(0,.211),(.013,.154),(.046,.098),(.147,.067),
                                   (.33,.052),(.69,.042),(.975,.035),(1,.013)]):
        row=[]
        for u,r in shape:
            flare=1+1.14*(1-u)*max(0,1-t/.29) if r>0 else 1
            x=.765+.021*u+t*(.49+.34*u)+flare*depth*r*(1-.52*u)
            z=13.8+1.45*u+t*(.645+.455*u)
            h=.17+floor(x)
            y=h+(1.49+.41*u-h)*t
            row.append((d*x,y,z))
            mesh.map(row[-1],(u,t))
            if not j:base.append((x,z))
        if j:
            mesh.join(lambda i:('sail',d,i in (0,1,5,6),j==7),last,row)
        last=row
    mesh.cap(('edge',d),row,np.mean(row,0))
    return base
# z, wing root half width, raised fold height, belly height, fold-to-cone blend.
STATIONS=[
    (0,0,0,0,0),(1.28,.313,.16,-.114,0),(2.50,.613,.231,-.208,0),
    (3.25,.8,.287,-.27,0),(4.73,.754,.377,-.37,0),(6.05,.715,.442,-.443,0),
    (7.65,.685,.464,-.497,0),(8.57,.682,.435,-.526,.04),(9.20,.69,.331,-.548,.1),
    (9.85,.697,.254,-.561,.16),(10.43,.705,.216,-.586,.32),
    (11.18,.69,.267,-.61,.48),(11.7,.644,.298,-.62,.60),
    (12.86,.565,.352,-.61,.73),(13.80,.513,.391,-.60,.88),
    (14.58,.491,.413,-.573,.95),(15.25,.46,.396,-.561,1),
    (15.89,.433,.382,-.565,1),(16.35,.40,.361,-.565,1)]
START=3

def wing(mesh,d):
    holes=[crescent(mesh,d,i) for i in range(3)]
    holes.extend([shoulder(mesh,d),sail(mesh,d)])
    # Round the transition at the trailing edge and bevel both sides of
    # the perimeter. Ends of each row coincide with the central keel.
    def edge(bevel):
        row=[(.8,3.25),(span-.286*bevel,14.14-.136*bevel)]
        for t in np.linspace(0,1,14)[:-1]:
            a=1-t
            x=2.01*a**3+3*1.31*t*a*a+3*1.15*t*t*a+.40*t**3
            z=13.54*a**3+3*13.46*t*a*a+3*14.88*t*t*a+16.35*t**3
            row.append((x-.035*bevel*a,z-.057*bevel*a))
        row.append((.4,16.35))
        return row
    outline=edge(1)+[(x,z) for z,x,*_ in STATIONS[START+1:-1][::-1]]
    surface(mesh,d,outline,holes,True)
    surface(mesh,d,outline,[],False)
    last=None
    for j,(b,h) in enumerate([(1,0),(0,-.067),(0,-.108),(1,-.17)]):
        pts=edge(b)
        row=[deck(d,x,z,h) for x,z in pts]
        if j==1:row[0],row[-1]=last[0],last[-1]
        if j==2:row[0],row[-1]=[deck(d,*p,-.17) for p in (pts[0],pts[-1])]
        if j:mesh.join(('rim',j,d),last,row,False)
        last=row

def section(d,z,w,high,low,q):
    # Centre valley, twin sharp folds, rolled gutter and continuous underside.
    if z==0:return [(0.,0.,0.)]*17
    h=(.17+floor(w))*min(z/3.25,1)
    y=floor(w)*min(z/3.25,1)
    front=[(0,.18),(.113,.47),(.292,1.08),(.391,1.10),(.461,.791),
           (.712,.40),(.782,.291),(.845,.137),(.922,.17),(1,0)]
    row=[]
    for u,v in front:
        crown=high+(h-high)*(1-(1-u*u)**.57)
        crease=u*h+v*(high-.32*h)
        row.append((d*w*u,(1-q)*crease+q*crown,z))
    row[-1]=(d*w,h,z)
    row.append((d*w,y,z))
    for u,v in [(1.01,.34),(.843,.59),(.566,.814),(.34,.91),(.13,.965),(0,1)]:
        x=w*u*(1+.11*q)
        f=(1-q)*v+q*sin(v*pi/2)
        row.append((d*x,y+(low-y)*f,z))
    return row

def hull():
    m=Shell()
    rows=[]
    for i,stationdata in enumerate(STATIONS):
        pos=section(1,*stationdata)
        neg=section(-1,*stationdata)
        for d,row in ((1,pos),(-1,neg)):
            for j,p in enumerate(row):m.map(p,j if i else 2.3)
            if i:
                prev=rows[-1][d]
                for j in range(1,len(row)):
                    if i>START and j==10:continue
                    # Split vertex normals on the sharp, folded centre valley,
                    # eave and underside. Average over the rounded cone.
                    tag=0 if j<=2 else 1 if j<=4 else 2 if j<=7 else 3 if j<=9 else 4 if j==10 else 5
                    if i>13:tag=0 if j<=9 else 5
                    m.face(('keel',d,tag),prev[j-1],prev[j],row[j],row[j-1])
        rows.append({1:pos,-1:neg})
    for d in (1,-1):wing(m,d)
    def full(ends):
        return ends[1]+ends[-1][-2:0:-1]
    # The sloping wing meets the circular collar in a single closed shell.
    # Keep the bore open right to the recessed turbine face.
    last=full(rows[-1])
    for z,r,group in [(16.46,.489,'shoulder'),(16.493,.482,'land'),
                      (16.527,.457,'groove'),(16.568,.46,'seat'),
                      (16.782,.401,'collar'),(16.83,.376,'lip'),
                      (16.83,.338,'edge'),(16.769,.326,'barrel'),(16.51,.295,'barrel')]:
        row=[(r*sin(a),-.11+r*cos(a),z) for a in np.arange(len(last))*2*pi/len(last)]
        m.join(group,last,row)
        last=row
    m.cap('inside',last,(0,-.11,16.491))
    return m

def orb():
    m=Shell()
    radius=growth['sphere_diameter'][0]/2
    yc=growth['core_h'][0]
    last=None
    for t in np.linspace(0,pi,17):
        row=[(radius*sin(t)*cos(a),yc+radius*cos(t),station+radius*sin(t)*sin(a))
             for a in np.arange(32)*pi/16]
        if last:m.join('orb',last,row)
        last=row
    return m

def disk(profile,outer=False):
    m=Shell()
    rows=[]
    for k,(r,h) in enumerate(profile):
        def point(a):
            # The thin annular gap widens and narrows as the vortex turns.
            dr=.19*(1.81-r)/.58 if outer else -.14*(r-.70)/.34
            radius=r+dr*(.5+.5*sin(2*a+.6*sin(4*a)))
            return (radius*cos(a),growth['ring_h'][0]+h,station+radius*sin(a))
        rows.append([point(a) for a in np.arange(48)*pi/24])
        v=([.51,.96,1,.94,.57,.51] if outer else [0,.38,.46,.41,.18,0])[k]
        for p in rows[-1]:m.map(p,v)
    for i,row in enumerate(rows):m.join(i,rows[i-1],row)
    return m

def lens():
    m=Shell()
    # A slim stepped meniscus in the vertical plane of the singularity.
    previous=None
    for i,t in enumerate(np.linspace(0,pi,29)):
        row=[(r*cos(t),.55+r*sin(t),station+z) for r,z in
             [(.659,-.244),(.806,-.164),(.94,-.007),(.891,.054),(.818,.169),(.659,.253)]]
        if previous:m.join(lambda j:('halo',j),previous,row)
        if i in (0,28):m.cap('end',row,np.mean(row,axis=0))
        previous=row
    return m

def assemble():
    out.mkdir(parents=True,exist_ok=True)
    shells={'body':hull(),'Core':orb(),'Arc':lens(),
            'Iris':disk([(.70,-.017),(.962,-.025),(1.04,0),(.99,.017),(.81,.026),(.70,.015)]),
            'Disk':disk([(1.23,-.035),(1.76,-.018),(1.81,.001),(1.753,.019),(1.32,.035),(1.23,.028)],True)}
    pieces={name:part.finish(name) for name,part in shells.items()}
    count=sum(p['triangles'] for p in pieces.values())
    print('Triangles',count,{name:p['triangles'] for name,p in pieces.items()})
    assert count<=6000
    records=json.loads((root.parent/'assets/registry.json').read_text())
    tools=runpy.run_path(str(root.parent/'assets/pack.py'))
    meshes={n:tools['read_piece']((out/(n+'.mesh')).read_bytes()) for n in sorted(pieces)}
    model=out/'EventHorizon.glb'
    tools['pack'](model,meshes)
    assert hashlib.sha256(model.read_bytes()).hexdigest()==records['models']['EventHorizon']['sha256']
    paint['bake'](out)
    key=hashlib.sha256()
    key.update((out/'Alloy.png').read_bytes())
    for name in pieces:pieces[name]['id']=records['meshes']['EventHorizon/'+name]
    data=dict(pieces=pieces,folder=key.hexdigest()[:12])
    (out/'model.json').write_text(json.dumps(data,indent=2))
    return data

def template():
    data=assemble()
    uri='rbxasset://textures/event_horizon_flighttest/'+data['folder']+'/'
    def props(keys,values):
        return ''.join('<%s>%.8g</%s>'%(a,v,a) for a,v in zip(keys,values))
    def content(key,file):
        return f'<Content name="{key}Content"><uri>{file}</uri></Content>'
    def highlights():
        # Two sockets tangent to each raised face, measured on its actual
        # centre curve. Only a credited fold lights that particular seam.
        rows=[]
        for i,ctrl in enumerate(CRESCENTS):
            A,B,T,D,E=np.array(ctrl,float)
            for d in (-1,1):
                def crest(t):
                    px,py=curved((A+E)/2,(B+D)/2,T,t)
                    x=(498.5-py)*span/446.5
                    z=(px-94)*16.83/1057
                    p=deck(d,x,z,.198*(1.085-.36*t*t-.0475)+.027)
                    return np.array(p)-data['pieces']['body']['center']
                for t,suffix in [(.125,'Start'),(.837,'End')]:
                    tangent=(crest(t+.001)-crest(t-.001))/.002
                    axis=unit(tangent)
                    across=unit(np.cross([d*slope,1,0],axis))
                    rot=np.stack([axis,across,np.cross(axis,across)],axis=1)
                    cf=props('XYZ',crest(t))+props(['R%d%d'%(k,j) for k in range(3) for j in range(3)],rot.flatten())
                    n=f"Ridge{2*i+(1 if d<0 else 2)}{suffix}"
                    rows.append(f'<Item class="Attachment" referent="Nova{n}"><Properties><string name="Name">{n}</string>'
                                f'<CoordinateFrame name="CFrame">{cf}</CoordinateFrame></Properties></Item>')
        return ''.join(rows)

    result=[]
    for name,piece in data['pieces'].items():
        xyz=props('XYZ',piece['size'])
        cf=props('XYZ',piece['center'])+props(['R%d%d'%(i,j) for i in range(3) for j in range(3)],np.eye(3).flatten())
        result.append(f'<Item class="MeshPart" referent="NovaPart{name}"><Properties>'
            f'<string name="Name">{name}</string><CoordinateFrame name="CFrame">{cf}</CoordinateFrame>'
            f'<Vector3 name="size">{xyz}</Vector3><Vector3 name="InitialSize">{xyz}</Vector3>'
            '<Color3uint8 name="Color3uint8">4294967295</Color3uint8><token name="Material">272</token><float name="Reflectance">0.015</float>'
            '<bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
            '<bool name="CanTouch">false</bool><bool name="CanQuery">false</bool>'
            '<bool name="Massless">true</bool><token name="CollisionFidelity">1</token>'
            +content('Mesh','rbxassetid://'+piece['id'])+content('Texture',uri+'Alloy.png')+'</Properties>'
            +(highlights() if name=='body' else '')+'</Item>')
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
        for fn in ['Alloy.png']:
            target=folder/fn
            if target.exists():
                assert target.read_bytes()==(out/fn).read_bytes(),fn
            else:
                shutil.copyfile(out/fn,target)
        print('Staged',folder)
