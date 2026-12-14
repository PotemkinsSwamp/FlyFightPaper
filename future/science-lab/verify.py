"""Check swept boxes against authored parts before exporting the place."""
from parts import *
from habitat import EXITS, UP, unit
from room import SEATS
from layout import *

def audit_support(m):
    # The full hangar box must land on a solid part at counter height.
    tops=[]
    for label,p,half,axes in m.solids:
        if label!='Worktop':continue
        d=abs(axes)@half
        if abs((p+d)[1]-TABLE)<.01:tops.append((p-d,p+d))
    n=0
    for k,lo,hi in m.supports:
        if k in ('desk-hangar','floor-fan','desk-runway-droop'):
            start=lo.copy()
            end=hi.copy()
            if k=='desk-runway-droop':
                # The last 8-10 studs are the deliberate turn down the front face.
                dim=2 if abs(lo[2])>250 else 0
                if lo[dim]>0:start[dim]+=10
                else:end[dim]-=10
                assert TABLE<=hi[1]<=TABLE+1
            else:assert abs(lo[1]-TABLE)<.05
            assert any(np.all(start[[0,2]]>=a[[0,2]]-.05) and np.all(end[[0,2]]<=b[[0,2]]+.05)
                       for a,b in tops),(k,lo,hi)
            n+=1
        if k=='school-chair':
            assert abs(lo[1]-RISE)<.05 and max(abs(lo[2]),abs(hi[2]))<1250
    assert n==34
    print('16 hangars, 16 cardboard strips, 2 fans supported')

def audit_exhibits(m):
    # Check the actual disc faces, including painted layers. A core with the
    # same top or bottom as a facing flickers as the camera changes angle.
    def label(obj):return obj.findtext('Properties/string[@name="Name"]')
    def vec(obj,key):
        return np.array([float(obj.findtext(f'Properties/*[@name="{key}"]/{a}')) for a in 'XYZ'])
    gallery=[]
    intervals={}
    kits=0
    for group in m.arena.findall('Item'):
        if label(group) in ('Beaker tower','S1 Horseshoe magnet','Rocket test tubes','S2 Power tower'):
            edges=[]
            for obj in group.findall('Item'):
                pos=vec(obj,'CFrame')
                axes=np.array([float(v.text) for v in obj.find('Properties/CoordinateFrame')][3:]).reshape(3,3)
                radius=vec(obj,'size')/2
                if obj.get('class')=='WedgePart':
                    # The arch's diagonal cuts away the two high -Z corners.
                    edges.extend(pos+axes@(radius*[x,y,z]) for x in (-1,1)
                                 for y,z in ((-1,-1),(-1,1),(1,1)))
                else:
                    half=abs(axes)@radius
                    edges.extend([pos-half,pos+half])
            low,high=np.min(edges,axis=0),np.max(edges,axis=0)
            # Exclude the three smaller batteries mounted on the west cart.
            if label(group)=='S2 Power tower' and high[0]<-650:continue
            assert label(group) not in intervals
            intervals[label(group)]=(low,high)
        if label(group)=='Sky observatory':
            for obj in group.findall('Item'):
                if label(obj) in ('Card facing','Fluted gallery'):
                    h=vec(obj,'size')[0]
                    y=vec(obj,'CFrame')[1]-TABLE
                    gallery.append((y-h/2,y+h/2))
        elif label(group).startswith('Desk kit '):
            kits+=1
            for obj in group.findall('Item'):
                pos=vec(obj,'CFrame')
                size=vec(obj,'size')
                # Project the rotated box onto the worktop. Preserve the strip
                # between hangars and clear the inset sink.
                pose=obj.find('Properties/CoordinateFrame')
                axes=np.array([float(v.text) for v in pose][3:]).reshape(3,3)
                half=abs(axes)@size/2
                assert min(abs(pos[0]-x) for x in (-900,0,900))+half[0]<50
                dz=abs(abs(pos[2])-1000)
                assert dz+half[2]<114 and dz-half[2]>39,(pos,half)
    assert sorted(gallery)==[(90,91),(91,96),(96,97)],gallery
    assert kits==12
    for name,neighbor,location in [('Beaker tower','S2 Power tower',BEAKER),
                                    ('S1 Horseshoe magnet','Rocket test tubes',MAGNET)]:
        lo,hi=intervals[name]
        margin=min(lo[0]+650,location[1]+80-hi[2],lo[2]-location[1]+80)
        gap=intervals[neighbor][0][0]-hi[0]
        assert margin>0 and gap>0 and abs(lo[1]-TABLE)<.1,(name,lo,hi)
        print(name,'table margin',round(margin,2),'neighbor gap',round(gap,2))


def audit_decor(m):
    # Baseboard on the south wall is five studs deep. Keep the locker flush,
    # on the floor and entirely outside the nearest launch counter and chair.
    groups={g.findtext('Properties/string[@name="Name"]'):g for g in m.arena.findall('Item')}
    def bounds(obj):
        values=[float(t.text) for t in obj.find('Properties/CoordinateFrame')]
        xyz=V(values[:3])
        dims=V([float(t.text) for t in obj.find('Properties/Vector3')])
        half=abs(V(values[3:]).reshape(3,3))@dims*.5
        return xyz-half,xyz+half
    locker=[bounds(p) for p in groups['Supply cabinet'].findall('Item')]
    lo,hi=np.min([l for l,h in locker],axis=0),np.max([h for l,h in locker],axis=0)
    assert lo[0]>1200 and abs(lo[1])<.01 and lo[2]>1114 and abs(hi[2]-(DEPTH/2-5))<.01,(lo,hi)
    for key in ('Glass cabinets','Field books -400','Field books 400'):
        shelves=[bounds(p) for p in groups[key].findall('Item') if p.findtext('Properties/string[@name="Name"]') in ('Back','Upright')]
        assert len(shelves)==(5 if key=='Glass cabinets' else 2)
        assert all(abs(l[1])<.01 and h[1]>FOG for l,h in shelves)
    def fixtures(group,part):
        rows=[bounds(o) for o in groups[group].findall('Item')
              if o.findtext('Properties/string[@name="Name"]')==part]
        assert len(rows)==5,(group,part,len(rows))
        return sorted(rows,key=lambda pair:pair[0][0])
    minerals='Collection 1'
    sill=min(bounds(o)[1][1] for o in groups[minerals].findall('Item')
             if o.findtext('Properties/string[@name="Name"]')=='Sill')
    for base,brass,rock in zip(*(fixtures(minerals,k) for k in ('Sample foot','Brass inlay','Stone bed'))):
        assert abs(base[0][1]-sill)<.01
        for a,b in ((base,brass),(brass,rock)):
            assert abs(a[1][1]-b[0][1])<.01 and min(a[1][0],b[1][0])>max(a[0][0],b[0][0])
    bugs='Collection -1'
    for card,body,pin,head in zip(*(fixtures(bugs,k) for k in ('Card','Abdomen','Mounting pin','Pin head'))):
        # The display faces -Z. Each pin goes through a body and card.
        assert abs(card[0][2]-body[1][2])<.01
        assert pin[1][2]>=card[1][2] and pin[0][2]<=body[0][2]
        for a in (body,card,head):
            assert (np.minimum(pin[1],a[1])>np.maximum(pin[0],a[0])).all()
    for part in ('Lower wing','Upper wing'):
        assert sum(o.findtext('Properties/string[@name="Name"]')==part for o in groups[bugs].findall('Item'))==10
    print('Five samples seated on sill, five pinned bodies and 20 shared wings')
    cards=[o.findtext('Properties/string[@name="Name"]') for o in groups['Elements'].findall('Item')]
    assert [n for n in cards if n.startswith('Paper art ')]==[f'Paper art {i}' for i in range(18)]
    print('18 element cards, seven shelf units rooted below fog, locker against baseboard')


def check(m):
    audit_decor(m)
    audit_exhibits(m)
    audit_support(m)
    names,centers,extents,axes=zip(*m.solids)
    centers,axes=np.array(centers),np.array(axes)
    extents=np.array(extents)
    tests=[]
    world=np.einsum('jik,jk->ji',abs(axes),extents)
    def corridor(label,start,end,pad):
        # Conservative in part space. An empty result guarantees clearance.
        a,b=V(start),V(end)
        mid=(a+b)*.5
        half=abs(b-a)*.5+V(pad)
        local=np.einsum('ji,jik->jk',centers-mid,axes)
        margin=np.einsum('i,jik->jk',half,abs(axes))
        blocked=np.where((abs(local)<extents+margin-1e-5).all(axis=1) &
                         (abs(centers-mid)<world+half-1e-5).all(axis=1))[0]
        overlaps=[]
        for k in blocked:
            dirs=np.cross(I[:,None,:],axes[k].T).reshape(9,3)
            if not (abs(dirs@(centers[k]-mid))>abs(dirs)@half+abs(dirs@axes[k])@extents[k]+1e-6).any():
                overlaps.append(k)
        assert not overlaps,(label,[(names[k],centers[k].tolist()) for k in overlaps[:4]])
        tests.append(label)
    for x in SEATS:
        for s in [-1,1]:
            corridor('runway',(x,TABLE+2.8,s*(DESK+69)),(x,TABLE+2.8,s*(DESK-105)),(16,2,0))
            corridor('climb',(x,TABLE+20,s*(DESK-105)),(x,TABLE+20,s*(DESK-330)),(16,15,0))
    # Check the complete plane at each position. A banked or diving plane
    # cannot be represented by a line through the centers of the elbows.
    poses=0
    for a,b,start,end in m.paths:
        vertical=max(start[1],end[1])>.001
        cross=unit(np.cross(start,UP)) if abs(start[1])<.9999 else V([1.,0.,0.])
        count=max(1,math.ceil(np.linalg.norm(b-a)/2))
        ids=np.where((abs(centers-(a+b)*.5)<world+abs(b-a)*.5+35).all(axis=1))[0]
        localAxes,scales=axes[ids],extents[ids]
        for t in np.linspace(0,1,count+1):
            f=unit(start*(1-t)+end*t)
            side=cross if vertical else unit(np.cross(f,UP))
            rot=np.column_stack([side,np.cross(side,f),f])
            p=a*(1-t)+b*t
            # Test the wide plane in either lane and both ways around every fork.
            for offset,half in ([(0,(16,6,14))] if vertical else
                               [(-8,(16,6,14)),(8,(16,6,14)),(-16,(6.5,4,10)),(16,(6.5,4,10))]):
                gap=centers[ids]-(p+side*offset)
                local=np.einsum('ji,jik->jk',gap,localAxes)
                relative=rot.T@localAxes
                proj=abs(relative)
                hits=(abs(local)<scales+np.einsum('i,jik->jk',half,proj)).all(axis=1)
                hits&=(abs(gap@rot)<half+np.einsum('jik,jk->ji',proj,scales)).all(axis=1)
                # The nine edge cross products complete the separating-axis test.
                blocked=[]
                for k in np.flatnonzero(hits):
                    dirs=np.cross(rot.T[:,None,:],localAxes[k].T).reshape(9,3)
                    spans=abs(dirs@rot)@half+abs(dirs@localAxes[k])@scales[k]
                    if not (abs(dirs@gap[k])>spans+1e-6).any():
                        blocked.append(ids[k])
                assert not len(blocked),('bend',p,offset,[(names[k],centers[k]) for k in blocked[:3]])
                poses+=1
        tests.append('tube')
    print(poses,'plane clearance samples')
    for x,z in EXITS:
        corridor('exit',(x,72,z),(x,380,z),(16,0,6))
    corridor('volcano',( -335,133+RISE,0),(335,133+RISE,0),(0,11,13))
    corridor('underpass',(-335,116,0),(335,116,0),(0,14,13))
    from lanes import LANES,spots
    pickup=spots()
    assert len(set(tuple(mark['at']) for mark in pickup))==len(LANES)==20
    for label,x,y,z,axis,reach,clear in LANES:
        d=V((reach,0,0) if axis=='x' else (0,0,reach))
        corridor(label,V((x,y,z))-d,V((x,y,z))+d,(0,12,17) if axis=='x' else (17,12,0))
    x,z=MAGNET
    corridor('magnet',(x,180+RISE,z-120),(x,180+RISE,z+120),(16,10,0))
    for x,z in (BEAKER,(320,-470)):
        corridor('gush',(x,390,z),(x,600,z),(36,10,36))
    corridor('magnifier',(740,300+RISE,-84),(895,300+RISE,-84),(0,11,16))
    corridor('tape',(-808,335+RISE,-145),(-808,335+RISE,-78),(16,8,0))
    for z in (-560,540):
        corridor('cart',(0,116,z-85),(0,116,z+85),(16,12,0))
    corridor('cart',(-1280,116,520),(-1120,116,520),(0,12,16))
    for s in [-1,1]:
        corridor('books',(530*s,116,-270*s),(675*s,116,-270*s),(0,12,13))
    for h in (143,243,343):
        corridor('ring',(-360,h-22,760),(-360,h+22,760),(13,0,13))
    # Protect the bypass lanes beside the new tables at wing height.
    for sx in (-1,1):
        for sz in (-1,1):
            for x in (715,1137):
                corridor('island side',(x*sx,245,300*sz),(x*sx,245,626*sz),(19,10,0))
            corridor('island front',(720*sx,242,258*sz),(1170*sx,242,258*sz),(0,10,19))
    corridor('eruption',(0,490,0),(0,920,0),(100,0,100))
    print(len(tests),'clear corridors, incl. 12 launches and 6 tube openings')
