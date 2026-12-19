"""Closed hull in starter studs. Nose is the origin. Positive Z points aft."""
import json,struct
import numpy as np
from shapely import Polygon
import build as wing

out=wing.out
group='Hull'
wing.group=group
wing.parts.clear()
def poly(n,points,color,coords=None):
    if color=='graphite':
        coords=[(40+19*(x+9),18+6*z+14*y) for x,y,z in points]
    elif color=='stripe':
        coords=[(104+(z-13)*187+y*72,534+24*y) for x,y,z in points]
    elif color=='foil':
        coords=[(64+5*(x+3),103+18*y+5*z) for x,y,z in points]
    wing.face(n,points,color,coords)

def strip(n,a,b,c,d,key):
    poly(n,[a,b,c,d],key)
    poly(n,[d,c,b,a],key)

def bridge(n,loops,colors):
    # Closed longitudinal folds. Loop order is clockwise looking forward.
    for (z,aa),(zz,bb) in zip(loops,loops[1:]):
        for i,(a,b) in enumerate(zip(aa,bb)):
            j=(i+1)%len(aa)
            poly(n,[(*a,z),(*b,zz),(*bb[j],zz),(*aa[j],z)],colors[i])
    for z,section in (loops[0],loops[-1]):
        for tri in wing.constrained_delaunay_triangles(Polygon(section)).geoms:
            q=list(wing.orient(tri,sign=-1 if z==loops[0][0] else 1).exterior.coords)[:-1]
            poly(n,[(x,y,z) for x,y in q],'inside' if n==1 else colors[0])

def plank(n,x,y,z,w,h,d,k,edge=None):
    shape=[(x-w/2,y+h/2),(x+w/2,y+h/2),(x+w/2,y-h/2),(x-w/2,y-h/2)]
    bridge(n,[(z-d/2,shape),(z+d/2,shape)],[k,edge or k,k,edge or k])

def screw(n,x,y,z,r,down=1):
    rim=wing.ring(x,z,r,16)
    for i,(a,b) in enumerate(rim):
        c,d=rim[i-1]
        for radius,height,nextRadius,nextHeight,k in [(1,0,1,.055,'dark'),(1,.055,.9,.09,'steel')]:
            points=[(x+(u-x)*s,y+h*down,z+(v-z)*s) for u,v,s,h in
                    [(c,d,radius,height),(c,d,nextRadius,nextHeight),(a,b,nextRadius,nextHeight),(a,b,radius,height)]]
            poly(n,points if down>0 else points[::-1],k)
    points=[(x+(u-x)*.90,y+.09*down,z+(v-z)*.90) for u,v in rim]
    if down>0:points.reverse()
    poly(n,points,None,[(102+(u-x)*77/r,903+(v-z)*77/r) for u,h,v in points])

def spine():
    folds=[]
    for z,w,h,d in [(0,.014,.009,.008),(2.95,.39,.23,.19),(9.99,1.058,.67,.69),(12.99,1.49,.70,.77),(13.69,1.62,.48,.62)]:
        folds.append((z,[(w*u,h*v if v>0 else d*v) for u,v in [
            (-1,-.04),(-.99,.04),(-.68,.15),(-.43,.72),(-.39,.76),(-.038,1),(0,.94),
            (.038,1),(.39,.76),(.43,.72),(.68,.15),(.99,.04),(1,-.04),(.43,-.56),(0,-1),(-.43,-.56)]]))
    bridge(1,folds,['gold','graphite','inside','rim','foil','crease','crease','foil','rim','inside','graphite','gold','inside','graphite','graphite','inside'])
    # The folds of both half wings end beside the body. A continuous web closes the seam.
    wing.plate(1,[(0,.1),(1.18,12.7),(1.95,13.32),(2,16.31),(1.73,16.62),(-1.73,16.62),(-2,16.31),(-1.95,13.32),(-1.18,12.7)],-.135,-.043,'inside','dark','inside')
    for side in [-1,1]:
        strip(1,(side*.018,.019,.035),(side*.163,.018,.32),(side*.862,.045,9.9),(side*.687,.046,9.9),'graphite')

def cover():
    # The bridge wraps over the folded spine. The three rounded slots
    # go through its top sheet, down to a dark recessed backing.
    rim=[(-1.02,10.12),(-.81,9.943),(-.46,9.943),(-.24,9.794),(.24,9.794),(.46,9.943),(.81,9.943),(1.02,10.12),(1.02,13.52),(-1.02,13.52)]
    holes=[]
    for z in (11.57,12.18,12.79):
        loop=wing.ring(0,z,.116,12)
        holes.append([(a+(.552 if a>=0 else -.552),b) for a,b in loop])
    wing.plate(2,rim,.786,.873,'gold','honey','honey',holes)
    plank(2,0,.738,12.015,1.62,.06,2.52,'crease')
    for s in (-1,1):
        section=[(s*.997,.874),(s*1.112,.751),(s*1.112,.025),(s*.994,.025),(s*.994,.701),(s*.891,.799)]
        colors=['edge','gold','honey','honey','honey','gold']
        if s<0: section=section[::-1]
        bridge(2,[(10.118,section),(13.52,section)],colors)
        plank(2,s*.973,.879,11.85,.023,.014,3.33,'edge')
    screw(2,0,.873,10.572,.345)

def tail():
    # Dark chute, folded yellow lip and two braced vertical fins.
    plank(3,0,.223,14.001,3.174,.708,1.14,'inside')
    plank(3,0,.488,15.384,2.944,.905,.065,'crease')
    plank(3,0,.001,15.14,3.03,.10,2.62,'dark')
    plank(3,0,1.116,14.94,3.103,.13,2.485,'graphite')
    plank(3,0,1.094,16.223,3.214,.17,.558,'gold','honey')
    plank(3,0,1.166,16.486,3.163,.047,.052,'edge')
    plank(3,0,-.029,16.425,3.182,.132,.16,'gold','honey')
    for s in (-1,1):
        plank(3,s*1.508,.523,15.114,.142,1.156,2.758,'gold','honey')
        plank(3,s*1.411,.489,15.954,.062,.97,1.032,'inside')
        plank(3,s*1.605,.019,14.854,.334,.095,3.296,'gold')
        left,right=s*1.647-.069,s*1.647+.069
        edge=[(.005,13.192),(2.028,14.29),(2.134,14.426),(2.134,16.83),(.106,16.225),(.005,16.052)]
        for x in (left,right):
            vertices=[(x,h,z) for h,z in edge]
            poly(4,vertices if x==right else vertices[::-1],'stripe')
        for j,(h,z) in enumerate(edge):
            a,b=edge[j-1]
            poly(4,[(left,h,z),(right,h,z),(right,a,b),(left,a,b)],'edge' if j in (1,2,3) else 'honey')
        plank(4,s*1.647,2.13,15.626,.157,.043,2.408,'gold','edge')
        plank(4,s*1.812,-.042,14.88,.22,.136,3.28,'graphite','dark')

def underside():
    # Follow the sealed wing pans. The two yellow transfer stripes sit on
    # their surface and lead to the centerline. No slots underneath.
    for side in (-1,1):
        def at(x,y,z):
            c,s=wing.C(wing.angle),wing.S(wing.angle)
            return (side*(3.2+s*x+c*z),y,8.13+c*x-s*z)
        points=[(2.25,.28),(1.46,.125),(-.19,-.16),(-.65,-.29),(-.83,-.54),(-.71,-.756)]
        for (x,z),(u,v) in zip(points,points[1:]):
            strip(5,at(x,-1.303,z-.106),at(x,-1.303,z+.106),at(u,-1.303,v+.106),at(u,-1.303,v-.106),'gold')
        for x,z in (points[0],points[-2]):
            px,py,pz=at(x,-1.302,z)
            screw(5,px,py,pz,.195,-1)

for job in (spine,cover,tail,underside):
    job()
faces=wing.parts[group]
stats=wing.save('Hull',faces)
stats.update(length=16.83,outlet=[0,.51,16.49])
print(wing.Counter(p[0] for p in faces),stats)
approved=json.loads((wing.here/'index.json').read_text())
total=len(faces)+2*approved['triangles']
print('Complete',total,'with all four strip meshes',total+4*approved['parts']['TrailSample']['triangles'])
assert total<=8000
assert abs(stats['size'][2]-stats['length'])<.01
assert 15.987<stats['outlet'][2]<16.502
assert .037<stats['outlet'][1]-.25 and stats['outlet'][1]+.25<1.009
raw=(out/'Hull.mesh').read_bytes()
_,stride,width,n,t=struct.unpack_from('<HBBII',raw,13)
assert t==len(faces) and len(raw)==25+stride*n+width*t
assert np.isfinite(np.ndarray((n,8),'<f',raw,25,(stride,4))).all()
(out/'Hull.json').write_text(json.dumps(stats))
