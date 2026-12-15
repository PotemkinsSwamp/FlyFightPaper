"""Snow Day overlay. Measure against the staged classroom, never mutate the town."""
import json
from math import sin,cos,hypot,pi,sqrt
from collections import defaultdict
import numpy as np
import shapely as geo
from shapely.geometry import box,Point,shape
import triangle

# The original finish on the bell and at Fountain Park stays a separate bake.
from build import Skin, color, radial, vein, name, SNOW, ICE, HERE, TAU, spire

def frame(i):
    p=i.find('Properties')
    cf=np.array([float(k.text) for k in p.find('CoordinateFrame[@name="CFrame"]')])
    size=np.array([float(k.text) for k in p.find('Vector3[@name="size"]')])
    return cf[:3],cf[3:].reshape(3,3),size

class Batches:
    def __init__(self):
        self.pieces=defaultdict(list)
        self.shared={}
    def add(self,kind,s):
        if not s.faces:return
        assert len(s.faces)<19500,(kind,len(s.faces))
        batches=self.pieces[kind]
        if not batches or len(batches[-1].faces)+len(s.faces)>15000:
            batches.append(Skin())
        target=batches[-1]
        offset=len(target.points)
        target.points.extend(s.points)
        target.faces.extend((a+offset,b+offset,c+offset) for a,b,c in s.faces)
    def items(self):
        def split(s):
            xyz=np.array([v for v,c in s.points])
            span=np.ptp(xyz,axis=0)
            if max(span)<2047:
                yield s
                return
            # Separate the batches spatially without cutting triangles.
            axis=span.argmax()
            groups=xyz[np.asarray(s.faces),axis].mean(axis=1)>0
            assert groups.any() and not groups.all()
            for high in [False,True]:
                part=Skin()
                ids={}
                for idx in np.flatnonzero(groups==high):
                    for v in s.faces[idx]:
                        if v not in ids:ids[v]=part.point(*s.points[v])
                    part.tri(*(ids[v] for v in s.faces[idx]))
                yield from split(part)
        for k,(_,model) in self.shared.items():yield k,model
        for k,parts in self.pieces.items():
            for j,s in enumerate(piece for batch in parts for piece in split(batch)):
                yield k+str(j+1),s

def outlines(g):
    if g.is_empty:return
    if g.geom_type=='Polygon':yield g
    elif hasattr(g,'geoms'):
        for part in g.geoms:yield from outlines(part)

def sheet(out,kind,region,base,step,ice=False):
    # Constrained patches stay inside the printed borders. Interior points
    # follow the edge so the drift can turn down without a vertical wall.
    for poly in outlines(region):
        if poly.area<13:continue
        poly=poly.simplify(.55)
        points=[]; lines=[]; holes=[]
        for j,ring in enumerate([poly.exterior,*poly.interiors]):
            loop=list(ring.segmentize(step).coords)[:-1]
            if j:holes.append(geo.Polygon(ring).representative_point().coords[0])
            count=len(points)
            lines.extend((count+k,count+(k+1)%len(loop)) for k in range(len(loop)))
            points.extend(loop)
        rim=len(points)
        for d in ([1.8] if ice else [3.4]):
            for inside in outlines(poly.buffer(-d,quad_segs=2)):
                for edge in [inside.exterior,*inside.interiors]:
                    points.extend(list(edge.simplify(.65).segmentize(step).coords)[:-1])
        x0,z0,x1,z1=poly.bounds
        grid=np.mgrid[x0:x1:step,z0:z1:step].reshape(2,-1).T
        grid+=np.sin(grid[:,::-1]*3.81)*step*.18
        inner=poly.buffer(-step*.55)
        points.extend(grid[geo.contains_xy(inner,*grid.T)])
        pts=np.asarray(points)
        # Prune coincident interior samples at very narrow necks.
        _,keep=np.unique(np.round(pts,4),axis=0,return_index=True)
        assert len(keep[keep<rim])==rim
        pts=pts[np.sort(keep)]
        spec=dict(vertices=pts,segments=lines)
        if holes:spec['holes']=holes
        result=triangle.triangulate(spec,'pQ')
        verts=result['vertices']
        dist=geo.distance(geo.points(verts),poly.boundary)
        surface=Skin()
        for j,((x,z),edge) in enumerate(zip(verts,dist)):
            ripple=sin(.082*x+.049*z)+.58*sin(.15*z-.043*x)+.28*cos(.43*x+.23*z)
            if ice:
                h=.164+.028*ripple
                c=color(ICE,1.34+.51*ripple+1.8*max(0,1-edge/6))
            else:
                h=(2.55+.60*ripple)*min(1,edge/3.2)**.45
                c=color(SNOW,1.15+2.32*min(1,edge/4)+.55*ripple)
            surface.point((x,base+(h if edge>.01 else -.13),z),c)
        for a,b,c in result['triangles']:
            surface.tri(a,c,b)
        out.add(kind,surface)

def ground(out,plan):
    # Keep the printed streets, bays, sidewalks, bridge crossings and park walks.
    rug=box(-1009,-709,1009,709)
    roads=geo.union_all([shape(r['line']).buffer(r['half_width']+3,join_style='mitre') for r in plan['roads']])
    river=shape(plan['river']).intersection(rug)
    pond=shape(plan['pond'])
    frozen=river.difference(roads).union(pond)
    buildings=[shape(b['footprint']).buffer(.8,join_style='mitre') for b in plan['buildings']]
    lots=[shape(p).buffer(.3) for p in plan['lots']]
    fan=[Point(f['x'],f['z']).buffer(81) for f in plan['fans']]
    park=Point(-215,225).buffer(90)
    avoid=geo.union_all([roads,river,pond,park,box(-105,-105,105,105),*fan,*lots,*buildings])
    lawns=rug.difference(avoid).buffer(-1.3,quad_segs=2).buffer(1.3,quad_segs=3)
    from warmth import sites
    pads=geo.union_all([Point(x,z).buffer(22,quad_segs=5) for x,z in sites()])
    for x,z in sites():
        for f in plan['fans']:
            assert hypot(x-f['x'],z-f['z'])>f['radius']+170, 'heater overlaps a Lift fan'
    assert lawns.contains(pads), 'heater pad left the open rug'
    sheet(out,'Drift',lawns.difference(pads),.6,25)
    sheet(out,'IceWater',frozen,.6,17,True)
    # Fine branching crazing sits just above frozen water, never over a road.
    cracks=Skin()
    for x in range(-985,1006,57):
        for z in range(-675,696,43):
            a=x+13*sin(z); b=z+14*cos(x)
            if not frozen.contains(Point(a,b).buffer(15)):continue
            def at(u,v):
                return (a+u*cos(x)-v*sin(x),.855,b+v*cos(x)+u*sin(x))
            vein(cracks,[(-13,2),(-4,-2),(0,1),(4,-1),(13,4)],.37,at)
            vein(cracks,[(0,1),(-3,4),(0,9)],.23,at)
    out.add('IceLines',cracks)
    # Cold air reaches the floor between the rug and the desks. Keep the
    # rug hem clear and leave irregular wood showing at the classroom edges.
    floor=box(-1396,-1096,1396,1096).difference(box(-1017,-717,1017,717))
    for x in range(-1200,1260,315):
        for sign in (-1,1):
            floor=floor.difference(Point(x,sign*1110).buffer(78+45*cos(.019*x),quad_segs=6))
    for z in range(-870,920,315):
        floor=floor.difference(Point(1400,z).buffer(119+48*sin(z),quad_segs=6))
    for side in (-1,1):
        sheet(out,'Floor',floor.intersection(box(-1400,0 if side>0 else -1100,1400,1100 if side>0 else 0)),0,47)

def roofs(out,plan,marks):
    # A patch needs continuous support at all three vertices and its center.
    # Separate samples across parapets, open shafts and other height jumps.
    maps=np.load(HERE/'surfaces.npz')
    covered=set()
    for key in maps:
        if key.endswith('_origin') or key=='train':continue
        grid=maps[key].astype(float)/16
        x0,z0=maps[key+'_origin']
        step=7 if grid.max()>80 else 4
        if key in ('cardboard-tube','classroom-bookshelf','backpack-cubby','cubby-shelf'):step=14
        if key=='desk-hangar':step=10
        if key in ('bus-stop','site-cabin'):step=2
        layer='Caps' if key in ('desk-hangar','cardboard-tube','classroom-bookshelf','backpack-cubby','cubby-shelf') else 'Roof'
        x,z=np.mgrid[1:grid.shape[0]:step,1:grid.shape[1]:step]
        h=grid[x,z]
        ok=h>max(2,.41*h.max())
        # Paper targets must still tip down onto the original surface.
        for a,b,c in marks:
            ok&=((x+x0-a)**2+(z+z0-c)**2>13**2)|(abs(h-b)>4)
        r,c=np.nonzero(ok)
        p=np.column_stack((x[r,c]+x0,h[r,c],z[r,c]+z0))
        ids=np.full(ok.shape,-1)
        ids[r,c]=np.arange(len(p))
        a,b,d,e=ids[:-1,:-1],ids[:-1,1:],ids[1:,:-1],ids[1:,1:]
        faces=np.vstack([np.stack(t,axis=-1).reshape(-1,3) for t in ((a,b,d),(d,b,e))])
        faces=faces[faces.min(axis=1)>=0]
        corners=p[faces]
        mid=corners.mean(1)
        top=grid[np.rint(mid[:,0]-x0).astype(int),np.rint(mid[:,2]-z0).astype(int)]
        faces=faces[(np.ptp(corners[:,:,1],axis=1)<step*1.68)&(abs(top-mid[:,1])<step*.92)]
        # Drop specks where only a single triangle fits.
        edges=defaultdict(list)
        for j,(a,b,c) in enumerate(faces):
            for i,k in ((a,b),(b,c),(c,a)):edges[tuple(sorted((i,k)))].append(j)
        adj=defaultdict(set)
        for entries in edges.values():
            if len(entries)==2:
                a,b=entries
                adj[a].add(b)
                adj[b].add(a)
        patch=Skin()
        while adj:
            todo=[next(iter(adj))]
            group=set()
            while todo:
                n=todo.pop()
                if n not in group:
                    group.add(n)
                    todo.extend(adj.pop(n,()))
            if len(group)<4:continue
            groupfaces=faces[list(group)]
            # Average the contour into rounded bends, slope the bottom
            # hem into the existing roof. No slabs spanning air gaps.
            rim=defaultdict(set)
            border=[]
            for a,b,c in groupfaces:
                for u,v in ((a,b),(b,c),(c,a)):
                    if len(edges[tuple(sorted((u,v)))])==1:
                        rim[u].add(v)
                        rim[v].add(u)
                        border.append((u,v))
            lookup={}
            base={}
            for i in np.unique(groupfaces):
                pos=p[i]
                if i in rim:pos=.68*pos+.32*p[list(rim[i])].mean(0)
                x1,y1,z1=pos
                wave=.52*sin(x1*.23+z1*.18)+.34*cos(.38*z1-.09*x1)
                amount=min(4.2,step*.88)*(.83+.20*wave)
                if i in rim:
                    base[i]=patch.point((x1,y1-1.1,z1),color(SNOW,1))
                    amount*=.65
                lookup[i]=patch.point((x1,y1+amount,z1),color(SNOW,(3 if i in rim else 3.65)+wave*.77))
            for a,b,c in groupfaces:patch.tri(lookup[a],lookup[b],lookup[c])
            for a,b in border:
                patch.tri(lookup[b],lookup[a],base[a])
                patch.tri(lookup[b],base[a],base[b])
        if patch.faces:
            if layer=='Roof' and h.max()>65:
                edge_ice(out,key,grid,x0,z0,marks)
            covered.add(key)
            out.add(layer,patch)
    missing={b['name'] for b in plan['buildings']}-covered
    assert not missing,missing
    print(len(covered),'roof and prop groups fitted')

def drift(s,loc,hx,hz,depth,phase=0,edges=12):
    # Rounded rectangular snow pads on car roofs, desks and sill edges.
    def sample(a,r,dy,shade):
        def flatten(f):return np.copysign(abs(f)**.48,f)
        w=.54*sin(3*a+phase)+.35*sin(7*a-2*phase)
        t=r*(.964+.032*w)
        return loc(hx*t*flatten(cos(a)),depth*dy*(.94+.12*w),hz*t*flatten(sin(a))),color(SNOW,shade)
    radial(s,[(.015,1,4),(.64,.92,4),(.94,.62,3),(1,-.17,1)],sample,edges)

def cap(s,pos,r,phase,steps=9):
    def dome(a,f,dh,c):
        u=f*(.81+.08*sin(3*a+phase)+.055*cos(5*a))
        return pos+r*np.array([u*cos(a),sqrt(1-u*u)+dh,u*sin(a)]),color(SNOW,c)
    radial(s,[(.015,.24,4),(.68,.18,4),(1,.095,3),(.97,-.18,1)],dome,steps)

def furniture(out,city):
    for i in city.findall('Item'):
        k=name(i)
        if k not in ('school-desk','car-taxi','car-sedan','car-hatchback','car-van','bus',
                     'tree-pine','tree-lollipop','tree-bushy','ceiling-light','ceiling-ring','bench'):continue
        pos,mat,sz=frame(i)
        x,y,z=pos
        outside=abs(x)>1400 or abs(z)>1100
        if outside and not (k.startswith('tree-') and -9200<x<-1400 and abs(z)<2700):continue
        sx,sy,sz=sz
        if k in ('tree-bushy','tree-lollipop','bench') and hypot(x+215,z-225)<=133:continue
        # One stored mesh per design. Reuse one normalized shape on every
        # instance with the same axes and proportions.
        identifier=('Outside_' if outside else 'Powder_')+k
        if k=='school-desk' and abs(z)<300:identifier+='_service'
        if identifier in out.shared:
            first,template=out.shared[identifier]
            template.frames.append((*pos,*mat.ravel(),sy/first))
            continue
        s=Skin()
        s.frames=[(*pos,*mat.ravel(),1.)]
        out.shared[identifier]=(sy,s)
        def pt(a,b,c):return np.array((a,b,c))
        if k=='tree-lollipop':
            cap(s,pt(0,sy*.123,0),sy*9.8/26,x,12)
        elif k=='tree-bushy':
            cap(s,pt(0,.346*sy,.11*sz),sy*4/26,z)
            for dx in [-.21,.24]:
                cap(s,pt(sx*dx,.27*sy,sz*.18),sy*3.55/26,x+dx,7)
        elif k=='tree-pine':
            for j,(r,base,peak) in enumerate([(9,4.1,17.1),(7.1,12.2,23.2),(5.3,19.45,30)]):
                def pine(a,f,h,c):
                    w=f*(.83+.07*cos(4*a+x))
                    return pt(r*sy*w*cos(a)/30,(peak-w*(peak-base)+h-15)*sy/30,r*sy*w*sin(a)/30),color(SNOW,c)
                radial(s,[(.01,1,4),(.63,1.35,4),(.94,1,3),(1,-.51,1)],pine,12)
        elif k=='bench':
            drift(s,lambda a,b,c:pt(a,b,c-.15*sz),sx*.48,sz*.32,.63,x)
        elif k=='school-desk':
            # Keep the center strip for the launch and student. Dual
            # service desks face across the short axis and need both pads.
            if abs(z)>300:
                for side in (-1,1):
                    drift(s,lambda a,b,c:pt(side*111+a,sy/2+b,c),49,99,4.5,x+side,30)
                    drift(s,lambda a,b,c:pt(side*87+a,sy/2+b,c-72),30,28,5.1,z+side,17)
            else:
                for side in (-1,1):
                    drift(s,lambda a,b,c:pt(a,sy/2+b,side*93+c),108,6,2.84,x,24)
        elif k=='ceiling-light':
            for side in (-1,1):
                drift(s,lambda a,b,c:pt(a,sy/2+b,side*(sz*.5-3)+c),sx*.47,3,2.3,z+side,20)
            for j in range(4):
                loc=pt((-58 if x<0 else 39)+6*j,-sy/2,sz*.41)
                spire(s,loc[0],loc[2],loc[1],2.45,12+7*(j%3),j)
        elif k=='ceiling-ring':
            last=None
            for j in range(15):
                a=(j-7)*.119
                row=[]
                for d,h,tone in [(-4,-1,1),(-3,1.3,3),(0,2.1,4),(3,1.2,3),(4,-1,1)]:
                    r=40+h*(1-.04*abs(j-7))+.3*cos(7*a)
                    row.append(s.point(pt(r*sin(a),r*cos(a)-3,d),color(SNOW,tone)))
                if last:s.strip(last,row)
                last=row
        else:
            top=sy*(.401 if k=='car-taxi' else .45 if k=='bus' else .49)
            span=.23 if k in ('car-sedan','car-hatchback','car-taxi') else .31
            drift(s,lambda a,b,c:pt(a,top+b,c-.062*sz),sx*.35,sz*span,.96,z)
    for i in next(v for v in city.findall('Item') if name(v)=='MonorailTrain').findall('Item'):
        slot=name(i).split('-')[-1]
        dims=frame(i)[2]
        s=Skin()
        drift(s,lambda x,y,z:(x,y+dims[1]*.478,z),dims[0]*.43,dims[2]*(.43 if slot=='2' else .34),1.4,int(slot),18)
        out.add('Train'+slot+'_',s)

def windows(out,room):
    for item in room.iter('Item'):
        if name(item)!='WindowGlass':continue
        (x,y,z),_,(sx,sy,sz)=frame(item)
        sill=Skin()
        drift(sill,lambda a,b,c:(x+8+c,y-sy/2+2.9+b,z-a),sz*.49,6.2,6.4,z,28)
        out.add('Sills',sill)
        pane=Skin()
        # A milk-blue veil behind the glazing softens the summer view.
        for u,v in [(-.5,-.5),(-.5,.5),(.5,.5),(.5,-.5)]:
            pane.point((x+1.64,y+v*sy,z+u*sz),bytes.fromhex('EEF7FF' if v<0 else '82B6E9'))
        pane.tri(0,1,2)
        pane.tri(0,2,3)
        out.add('Veil',pane)
        frost=Skin()
        # Thin feathered crystals grow inwards from the cold margins.
        for side in [-1,1]:
            for j in range(0,17,2):
                offset=(j-8)*18.6
                tall=26+35*(.5+.5*cos(.4*j+z))+23*(j%3==0)
                def spot(a,b):
                    return (x+1.97,y+side*(sy/2-2-b),z+offset-a*side)
                lean=.38*sin(z+1.7*j+side)
                path=[(0,0),(.32*lean*tall,.35*tall),(.87*lean*tall,.71*tall),(lean*tall,tall)]
                vein(frost,path,1.3,spot)
                for sign in [-1,1]:
                    for a,b in path[1:3]:
                        vein(frost,[(a,b),(a+sign*.11*tall,b+.11*tall),(a+sign*.16*tall,b+.19*tall)],.84,spot)
        out.add('Frost',frost)
        edge=Skin()
        for side in [-1,1]:
            prev=None
            for j in range(53):
                t=j/52
                depth=18+10*cos(12*t+z)+4*cos(47*t)+4*sin(82*t)
                row=[edge.point((x+1.8,y+side*(sy/2-f*depth),z+side*sz*(t-.5)),color(SNOW,c)) for f,c in [(0,4),(.51,3),(1,2)]]
                if prev:edge.strip(prev,row)
                prev=row
        out.add('Rime',edge)
    planets=Skin()
    for i in room.iter('Item'):
        if name(i) not in ('Earth','Jupiter') or i.find('Properties/Vector3[@name="size"]') is None:continue
        pos,mat,sz=frame(i)
        if pos[1]<440 or min(sz)<30:continue
        def polar(a,f,dh,c):
            u=(.74+.09*sin(8*a)+.054*cos(3*a))*f
            return pos+sz*.5*np.array((u*cos(a),sqrt(1-u*u)+.069*dh,u*sin(a))),color(SNOW,c)
        radial(planets,[(.01,1,4),(.42,1.2,4),(.73,1.15,3),(.92,.96,4),(1,.29,2),(.97,-1,0)],polar,46)
    out.add('Polar',planets)

def snowfall(out):
    # Two repeating volumes of small faceted flakes, moved together.
    rng=np.random.default_rng(732)
    for layer in range(2):
        s=Skin()
        for v in rng.uniform([-680,-302,-535],[680,302,535],size=(330,3)):
            r=rng.uniform(.64,1.24)
            corner=[s.point(v+r*np.array(offset),color(SNOW,4)) for offset in
                    ((1,0,0),(-.5,0,.87),(-.5,0,-.87),(0,1,0),(0,-1,0))]
            for a in range(3):
                b=(a+1)%3
                s.tri(corner[a],corner[3],corner[b])
                s.tri(corner[b],corner[4],corner[a])
        out.add('Flakes'+str(layer)+'_',s)

def classroom(room,city):
    plan=json.loads((HERE.parents[1]/'assets/rug/replan-v4.json').read_text())
    settings=json.loads((HERE.parents[1]/'config/gameplay.json').read_text())
    out=Batches()
    ground(out,plan)
    roofs(out,plan,[row['at'] for row in settings['world']['paper_targets']])
    furniture(out,city)
    windows(out,room)
    snowfall(out)
    return out.items()

def edge_ice(out,key,grid,x0,z0,marks):
    """Use a short group on an exposed lip. Never create a hazard column."""
    seed=sum((j+1)*ord(c) for j,c in enumerate(key))
    roof=grid.max()
    for turn in range(4):
        i=(seed+turn)%4
        profile=np.rot90(grid,i)
        choice=[]
        # Look for a real ledge with room for the full drop. Reject a lip
        # if it fronts a narrow obstruction, doorway, target or lower roof.
        for y in range(6,profile.shape[1]-7,3):
            cols=profile[:,y-5:y+6]
            k=np.argmax(cols[:,5]>.6*roof)
            if k<1 or k+3>=len(cols):continue
            h=cols[k,5]
            if h<50 or np.max(abs(cols[k:k+3]-h))>2.2:continue
            if cols[:k].max()>h-22:continue
            choice.append((h,k,y))
        if not choice:continue
        choice.sort(reverse=True)
        h,k,y=choice[seed%min(6,len(choice))]
        def world(a,b):
            return ((a+x0,b+z0),(b+x0,grid.shape[1]-1-a+z0),
                    (grid.shape[0]-1-a+x0,grid.shape[1]-1-b+z0),
                    (grid.shape[0]-1-b+x0,a+z0))[i]
        x,z=world(k,y)
        if any(hypot(x-a,z-c)<22 and abs(h-b)<28 for a,b,c in marks):continue
        cluster=Skin()
        for j in range(3):
            x,z=world(k-.6,y-4+j*4)
            spire(cluster,x,z,profile[k,y-4+4*j],1.75,8+(seed+j*7)%10,j)
        out.add('EaveIce',cluster)
        break
