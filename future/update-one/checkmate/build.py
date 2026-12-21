"""Checkmate. Offline Roblox mesh authoring in nose-first stud coordinates."""
from pathlib import Path
from math import pi,sin,cos
import struct, json, hashlib
from collections import defaultdict
import numpy as np

root=Path(__file__).resolve().parent
spec=json.loads((root/'map.json').read_text())
out=root.parents[3]/'Vault'/'Checkmate'/'Art'
palette=['ebony','shadow','gold','light','brass','green','jade','leaf','glint','check','ivory','felt']
group=defaultdict(list)

def unit(x):
    return x/np.maximum(np.linalg.norm(x,axis=-1,keepdims=True),1e-9)

def uv(mat,v,n):
    x,y,z=v
    if mat in ('top','reverse'):
        return ((z-3.25)*68+25, (abs(x)-.8)*69+(528 if mat=='reverse' else 21))
    if mat=='knight':
        # Inverse bilinear coordinates on the two green fin faces.
        t=(y-.215)/1.3
        for _ in range(4):
            s=(z-13.29-.995*t)/(2.25-.41*t)
            t=(y-.215-.005*s)/(1.251+.075*s)
        return 28+292*s,273+196*(1-t)
    if mat=='check':
        return 780+(z-3)*20,511+abs(x)*5.6
    if mat=='stamp':
        return (908+np.clip(x,-.72,.72)*143,861-np.clip(z-10,-.95,.95)*143)
    # A broad painted bounce across the curved metal and turned ebony remains
    # readable in the unlit hangar view. Local normals, never screen coordinates.
    row=palette.index(mat)
    h=(.61*n[0]+.16*n[2]+.31*n[1])
    if mat=='ebony':
        # Continuous vertical sheen on the turned stem, independent of ring count.
        return 898+100*n[0],30+16*sin(1.8*y+z)
    if mat in ('gold','light','brass'):
        h=.49*n[0]+.25*n[1]+.24*n[2]+.21*sin(2.6*x+z*4)
    return (898+101*np.clip(h+.13*sin(2*z+x),-1,1),32+row*56+17*sin(z*.53+y+x))

def solid(name,rings,paint,first,last,smooth=0,loop=False):
    """Closed section strip. Orient the entire shell, sharing shading only across shallow bends."""
    a=np.array(rings,float);L,N,_=a.shape
    v=a.reshape((-1,3));faces=[];materials=[]
    def add(i,j,k,m):
        faces.append((i,j,k));materials.append(m)
    for b in range(L if loop else L-1):
        for j in range(N):
            u=b*N+j;w=b*N+(j+1)%N
            m=paint(b,j) if callable(paint) else paint
            add(u,w,(w+N)%len(v),m);add(u,(w+N)%len(v),(u+N)%len(v),m)
    e=(L-1)*N
    if not loop:
        for j in range(1,N-1):
            add(0,j+1,j,first);add(e,e+j,e+j+1,last)
    f=np.array(faces)
    p,q,r=v[f].transpose((1,0,2))
    normals=np.cross(q-p,r-p)
    volume=(normals*p).sum()/6
    assert abs(volume)>1e-10 and min(np.linalg.norm(normals,axis=1))>1e-10,(name,volume)
    if volume<0:f=f[:,::-1];normals=-normals
    fn=unit(normals)
    owners=defaultdict(set)
    for face,n in zip(f,fn):
        for i in face:owners[i].add(tuple(n.round(6)))
    for face,n,m in zip(f,fn,materials):
        vs=[]
        for i in face:
            nn=unit(np.sum([w for w in owners[i] if np.dot(w,n)>smooth],axis=0)) if smooth else n
            vs.append((v[i],nn,np.array(uv(m,v[i],nn))/1024))
        group[name].append(vs)

def roundpart(name,profile,colors,at=(0,0,11.27),segments=24,axis=1,phase=0,smooth=.64):
    rings=[]
    for h,r in profile:
        row=[]
        for a in np.arange(segments)*2*pi/segments+phase:
            p=[r*cos(a),h,r*sin(a)]
            if axis==2:p=[p[0],p[2],p[1]]
            row.append(np.array(at)+p)
        rings.append(row)
    if isinstance(colors,str):colors=[colors]*(len(profile)-1)
    assert len(colors)==len(profile)-1
    solid(name,rings,lambda b,j:colors[b],colors[0],colors[-1],smooth)

def ball(name,c,r,col,n=8):
    roundpart(name,[(r*sin(t),r*cos(t)) for t in [-1.40,-.78,0,.78,1.40]],col,c,n,smooth=.32)

def queen():
    # A single curved contour follows the five widths of the approved queen.
    q=[(.195,.575),(.211,.636),(.25,.67),(.314,.661),(.363,.617),(.395,.537),
       (.421,.476),(.452,.444),(.466,.459),(.503,.455),(.519,.424),(.56,.411),
       (.67,.352),(.805,.298),(.918,.271),(1.02,.273),(1.105,.297),(1.19,.34),
       (1.245,.403),(1.28,.44),(1.324,.45),(1.385,.425),(1.46,.348),(1.519,.222),
       (1.536,.062),(1.587,.056)]
    cols=['ebony']*(len(q)-1)
    for i,col in {1:'shadow',2:'ebony',6:'shadow',7:'brass',8:'gold',9:'light',18:'brass',19:'gold',20:'light',24:'gold'}.items():cols[i]=col
    # Keep a round, weighted foot, lengthen the concave neck and leave
    # the beads spherical. The stem carries most of the added height.
    def level(y):
        return np.interp(y,[.195,.504,.918,1.28,1.536,1.587],[.337,.702,1.323,1.931,2.278,2.353])
    q=[(level(y),r*np.interp(y,[.195,.504,.918,1.28,1.587],[1.06,1.08,1.04,1.065,1.1])) for y,r in q]
    roundpart('Queen1',q,cols,segments=22)
    ball('Queen1',(0,2.427,11.27),.103,'ebony',12)
    # An actual hollow, scalloped coronet. Each crest meets its bead.
    rings=[]
    for h,r,dy,dr in [(1.28,.425,0,0),(1.331,.477,0,0),(1.352,.48,.197,.05),
                       (1.361,.468,.196,.049),(1.345,.446,.194,.051),(1.304,.411,0,0)]:
        ring=[]
        for a in np.arange(48)*pi/24:
            wave=(1-.5*(1-cos(8*a)))**2
            width=(r+dr*wave)*1.065
            ring.append([width*cos(a),level(h+dy*wave),11.27+width*sin(a)])
        rings.append(ring)
    # Bottom closure through the hidden cup. No flat surface across the scallops.
    solid('Queen1',rings,lambda b,j:['gold','gold','light','gold','brass'][b],'brass','brass',.75)
    for i in range(8):
        a=i*pi/4
        ball('Jewel'+str(1+i%4),(.56*cos(a),level(1.553),11.27+.56*sin(a)),.062,'light')

def spine():
    # V-folded bottom, rounded shoulders, twin gold pinstripes. Final section
    # reduces to the nozzle. Shell footprints include the entire gold cap.
    stations=[(0,.004,.001,-.006),(2.38,.625,.107,-.35),(2.42,.635,.11,-.36),
              (3.25,.84,.154,-.45),(5.5,.961,.216,-.664),(9.15,1.053,.241,-.90),
              (10.85,1.11,.242,-.97),(12.26,1.12,.24,-1.015),
              (13.03,1.342,.225,-1.066),(14.14,1.227,.22,-1.091),
              (15.64,1.078,.162,-1.126),(15.88,.908,.12,-1.133),
              (16.17,.69,.067,-1.14),(16.41,.563,.013,-1.113)]
    rows=[]
    for s,w,h,low in stations:
        edge=h*.758
        side=[(0,h),(.034*w,h-.06*edge),(.09*w,h-.29*edge),(.69*w,h-.86*edge),(.944*w,h-1.25*edge),
              (w,h-1.57*edge),(.99*w,low*.34),(.91*w,low*.43),(.87*w,low*.465),
              (.42*w,low*.85),(.12*w,low*.972),(0,low)]
        if s>=13.03:
            # One skin from the centre seam to the fuselage belly. The fins
            # sit directly in this shoulder. No overlapping support plates.
            side=[(0,h),(.033*w,h-.008),(.095*w,h-.024),(.63*w,h-.076),
                  (w-.08,.108),(w,.071),(w-.02,-.085),(.87*w,-.305),
                  (.826*w,-.33),(.45*w,low*.84),(.12*w,low*.97),(0,low)]
            t=np.interp(s,[15.64,15.88,16.17,16.41],[0,.28,.72,1.])
            side=[((1-t)*x+t*.563*sin(pi*i/11),(1-t)*y+t*(-.55+.563*cos(pi*i/11))) for i,(x,y) in enumerate(side)]
        rows.append([[x,y,s] for x,y in side]+[[-x,y,s] for x,y in side[-2:0:-1]])
    def shell(b,j):
        i=min(j,21-j)
        if b>=11 and i in (4,5,6,7):return 'ebony'
        if b<2:return ['light','light','gold','light','gold','brass','brass','gold','gold','gold','light'][i]
        return ['gold','shadow','ebony','ebony','gold','green','green','gold','ebony','ebony','ebony'][i] if not (i>=8) else 'stamp'
    solid("body",rows,shell,'light','shadow',.91)
    roundpart('body',[(16.36,.535),(16.45,.60),(16.76,.60),(16.83,.569),(16.83,.51),(16.76,.485),(16.49,.463)],
              ['ebony','ebony','gold','light','gold','green'],(0,-.55,0),20,axis=2)
    roundpart('Jet',[(16.51,.442),(16.54,.452)],'jade',(0,-.55,0),16,axis=2)
    # Octagonal plinth
    rings=[]
    for y,w,l in [(.026,.78,.81),(.146,.86,.90),(.296,.815,.86),(.345,.744,.806)]:
        rings.append([(w*cos(a)/cos(pi/8),y,11.27+l*sin(a)/cos(pi/8)) for a in np.arange(8)*pi/4+pi/8])
    solid('body',rings,lambda b,j:('brass','gold','light')[b],'brass','gold')
    def diamond(name,rows,cols):
        rings=[]
        for y,w,l in rows:
            rings.append([(0,y,7.4-l),(w,y,7.4),(0,y,7.4+l),(-w,y,7.4)])
        solid(name,rings,lambda b,j:cols[b][j],'brass',cols[-1][0])
    diamond('body',[(.033,.63,1.85),(.225,.66,1.89),(.267,.619,1.82)],
            [['brass','gold','gold','gold'],['light','gold','light','gold']])
    diamond('Stone',[(.254,.57,1.68),(.368,.326,1.025),(.465,.028,.59)],
            [['jade','green','green','leaf'],['glint','green','jade','leaf']])

def laurels(side,height):
    """Small raised, folded foil leaves on a dark green paper backing."""
    name='LaurelLeft' if side<0 else 'LaurelRight'
    # One stalk down the centre of each branch, all coordinates on the tilted wing.
    def stalk(t):
        u=1-t
        return (u**3*np.array([1.025,7.66])+3*t*u*u*np.array([3.52,8.32])
                +3*t*t*u*np.array([5.00,10.28])+t**3*np.array([5.2,13.29]))
    def rail(p,dirn,width,relief,stem=False):
        x,z=p
        n=unit(np.array([-dirn[1],dirn[0]]))
        coords=[(-1,-.009),(-1,.022),(-.783,.037),(0,relief),(.783,.037),(1,.022),(1,-.009)]
        if stem:coords=[(-1,-.01),(-1,.031),(-.70,.059),(.55,.065),(1,.029),(1,-.01)]
        row=[]
        for a,h in coords:
            xx,zz=p+n*width*a
            assert xx<.80+(zz-3.25)*6.684/10.89 and zz<14.09,(xx,zz)
            row.append([side*xx,height(xx)+h,zz])
        return row
    rows=[rail(stalk(t),stalk(t+.001)-stalk(t-.001),.093-.055*t,.08,True)
          for t in np.linspace(0,.79,13)]
    solid(name,rows,lambda b,j:('green','light','gold','brass','green','green')[j],'gold','green')
    # Seven leaves. Alternate sides of the stem and taper the last leaf back
    # toward the leading edge. Each half of the fold has its own foil tone.
    for i,(t,tx,tz,bend,width) in enumerate([
        (.095,3.41,7.99,-.205,.31),(.175,2.50,9.93,.20,.35),
        (.32,4.48,9.95,-.14,.355),(.414,3.52,11.34,.24,.36),
        (.563,5.40,11.64,-.06,.319),(.65,4.47,12.77,.24,.34),
        (.775,5.97,13.58,-.12,.33)]):
        p=stalk(t);d=np.array([tx,tz])-p
        n=unit(np.array([-d[1],d[0]]))
        row=[]
        for u,w in [(0,.13),(.22,.79),(.465,1.),(.73,.633),(.905,.21),(1,.024)]:
            pos=p+d*u+4*bend*u*(1-u)*n
            dr=d+4*bend*(1-2*u)*n
            row.append(rail(pos,dr,width*w,.043+.078*w))
        def gilt(b,j):
            if j in (0,1,4,5,6):return 'green'
            return 'light' if j==(2 if i%2 else 3) else 'gold'
        solid(name,row,gilt,'green','gold')

def wings():
    from shapely.geometry import Polygon,box
    T=spec['starter']['wing_tip_x']
    a,b,c=(.80,3.25),(T,14.14),(.80,14.14)
    def y(x):return -.51*(x-.80)/(T-.80)
    for d in [-1,1]:
        def plate(name,points,levels,edge,bottom,top):
            rings=[[(d*x,y(x)+h,s) for x,s in row] for row,h in zip(points,levels)]
            solid(name,rings,edge,bottom,top)
        outline=np.array([a,b,c])
        inner=outline.copy()
        inner[0]+=(0,.118);inner[1]-=(.113,.044);inner[2]-=(0,.044)
        plate('body',[inner,outline,outline,inner],[-.145,-.094,-.04,0],
              lambda b,j:['gold','green','gold'][b],'reverse','top')
        # The gold tips fold over the two faces. The cap intersects the edge rail.
        tip=[(T-.61,13.16),(T,14.14),(T-1.04,14.14)]
        inset=[(T-.616,13.22),(T-.087,14.11),(T-.995,14.11)]
        plate('body',[inset,tip,tip,inset],[-.165,-.144,.012,.031],
              lambda b,j:['light','gold','light'][b],'gold','gold')
        for i in range(5):
            for j in range(8):
                if (i+j)%2:continue
                x=.90+i*1.45;s=14.10-j*1.45
                p=Polygon(inner).intersection(box(x,s-1.45,x+1.45,s))
                if p.area<.002:continue
                tile=list(p.exterior.coords[:-1])
                if i+j!=2:
                    plate('body',[tile,tile],[-.015,.007],'check','check','check')
                    continue
                # The rim and centre meet along one boundary. No overlapping
                # faces or extra shells above the original checker.
                assert len(tile)==4 and p.area>2.09
                inset=np.array(tile)
                inset+=(np.mean(inset,axis=0)-inset)*.076
                plate('Check'+str(i+1),[inset,inset],[-.015,.007],'check','check','check')
                rings=[[(d*x,y(x)+h,s) for x,s in row] for row,h in
                       ((tile,-.015),(tile,.007),(inset,.007),(inset,-.015))]
                solid('Rim'+str(i+1),rings,'check',None,None,loop=True)
        laurels(d,y)
        # Raked vertical stabilisers. The leading and trailing edges converge
        # slightly at the top. Flare the outside edge away from the crown.
        def panel(name,points,t,skin,trim,bevel=.015):
            def side(offset,shrink):
                c=np.mean(points,axis=0)
                vs=[]
                for z,h in points:
                    z,h=c+(np.array([z,h])-c)*(1-shrink)
                    x=1.105-.102*(z-14.12)+.113*h+offset
                    vs.append((x*d,h,z))
                return vs
            solid(name,[side(-t,bevel),side(-t*.68,0),side(t*.68,0),side(t,bevel)],
                  lambda b,j:trim if j!=2 else 'light',skin,skin)
        panel('body',[(13.03,.018),(15.64,.025),(16.37,1.736),(14.24,1.635)],.068,'ebony','gold')
        panel('Inlay',[(13.29,.215),(15.54,.22),(16.125,1.546),(14.285,1.466)],.074,'knight','shadow')
        # Three bevelled battlements on each fin. Individual bases follow the rail.
        def edge(u,h):
            return 14.20+2.18*u+(.70-.33*u)*(h-1.63),h+.105*u
        panel('body',[edge(0,1.56),edge(1,1.56),edge(1,1.672),edge(0,1.672)],.076,'gold','gold')
        for i in range(3):
            u=i*.377
            panel('body',[edge(u,1.646),edge(u+.246,1.646),edge(u+.246,1.915),
                          edge(u+.22,1.94),edge(u+.035,1.94),edge(u,1.89)],.077,'gold','gold',.043)

def export(name,faces,out=out):
    rows=[];idx=[];refs={}
    for f in faces:
        p,n,uv=[np.stack(c) for c in zip(*f)]
        assert np.min(uv)>0 and np.max(uv)<1,(name,uv)
        e,t=p[1:]-p[0];s,v=uv[1:]-uv[0]
        det=s[0]*v[1]-s[1]*v[0]
        face=[]
        for i,q in enumerate(n):
            tang=(v[1]*e-s[1]*t)*np.sign(det)
            tang-=q*np.dot(q,tang)
            if np.linalg.norm(tang)<1e-6:tang=np.cross(q,[1,0,0] if abs(q[0])<.9 else [0,1,0])
            row=(*p[i],*q,*uv[i],*np.round(127*unit(tang)),127 if det>0 else -127)
            if row not in refs:
                refs[row]=len(rows)
                rows.append(row)
            face.append(refs[row])
        idx.append(face)
    v=np.array(rows)
    low=v[:,:3].min(0);high=v[:,:3].max(0);center=(low+high)/2
    v[:,:3]-=center
    with (out/(name+'.mesh')).open('wb') as fp:
        fp.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,len(v),len(faces)))
        for a in v:fp.write(struct.pack('<8f4b',*a[:8],*map(int,a[8:])))
        fp.write(np.array(idx,'<u4').tobytes())
    return dict(center=center.round(6).tolist(),size=(high-low).round(6).tolist(),triangles=len(faces))

def assemble():
    import runpy
    group.clear()
    out.mkdir(parents=True,exist_ok=True)
    queen();spine();wings()
    pieces={k:export(k,t) for k,t in group.items()}
    runpy.run_path(str(root/'finish.py'))['paint'](out,palette,spec)
    key=hashlib.sha256()
    for n in sorted([name+'.mesh' for name in pieces]+['Board.png','Satin.png','Metal.png']):
        key.update((out/n).read_bytes())
    manifest=dict(pieces=pieces,folder=key.hexdigest()[:12])
    (out/'model.json').write_text(json.dumps(manifest,indent=2))
    print('Triangles',sum(d['triangles'] for d in pieces.values()),'in',len(pieces),'MeshParts')
    return manifest

def template():
    data=assemble()
    import runpy
    records=json.loads((root.parent/'assets/registry.json').read_text())
    tools=runpy.run_path(str(root.parent/'assets/pack.py'))
    parts={n:tools['read_piece']((out/(n+'.mesh')).read_bytes()) for n in sorted(data['pieces'])}
    glb=out/'Checkmate.glb'
    tools['pack'](glb,parts)
    assert hashlib.sha256(glb.read_bytes()).hexdigest()==records['models']['Checkmate']['sha256']
    for filename in ('Board.png','Satin.png','Metal.png'):
        assert hashlib.sha256((out/filename).read_bytes()).hexdigest()==records['images']['Checkmate/'+filename]['sha256']
    def props(keys,values):
        return ''.join('<%s>%.8g</%s>'%(a,v,a) for a,v in zip(keys,values))
    def content(key,asset):
        return f'<Content name="{key}Content"><uri>rbxassetid://{asset}</uri></Content>'
    maps=''.join(content(field,records['images']['Checkmate/'+file]['id']) for field,file in [
        ('ColorMap','Board.png'),('RoughnessMap','Satin.png'),('MetalnessMap','Metal.png')])
    result=[]
    for name,piece in data['pieces'].items():
        xyz=props('XYZ',piece['size'])
        cf=props('XYZ',piece['center'])+props(['R%d%d'%(i,j) for i in range(3) for j in range(3)],np.eye(3).flatten())
        result.append(f'<Item class="MeshPart" referent="CheckmatePart{name}"><Properties>'
            f'<string name="Name">{name}</string><CoordinateFrame name="CFrame">{cf}</CoordinateFrame>'
            f'<Vector3 name="size">{xyz}</Vector3><Vector3 name="InitialSize">{xyz}</Vector3>'
            '<Color3uint8 name="Color3uint8">4294967295</Color3uint8><token name="Material">272</token>'
            '<bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
            '<bool name="CanTouch">false</bool><bool name="CanQuery">false</bool>'
            '<bool name="Massless">true</bool><token name="CollisionFidelity">1</token>'
            +content('Mesh',records['meshes']['Checkmate/'+name])+'</Properties>'
            +f'<Item class="SurfaceAppearance" referent="CheckmateFinish{name}"><Properties>'
            +'<string name="Name">Lacquer</string>'+maps+'</Properties></Item></Item>')
    return ''.join(result)

if __name__=='__main__':
    template()
