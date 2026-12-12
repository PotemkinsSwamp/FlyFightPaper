"""Star Lab. Coordinates in tray studs. See the approved observatory front and side studies."""
from math import sin, cos, pi, tau, atan2, sqrt
import numpy as np
from parts import V, yaw, I
from north import pitch, roll

NAVY, INK, EDGE, STEEL = '252443', '110F23', '41426A', '8B93BB'
KRAFT, PAPER, WOOD, CUT = 'D39152', 'F5BF79', 'E7AB67', '88451D'
FOIL, CREAM, GOLD, LIGHT = 'D4C3AA', 'FBE2BA', 'F9B72A', 'FFE555'
ORIGIN = V((6,0,-5))


def board(p, name, center, size, r=I, flute=10):
    """Two card skins over a corrugated core. The ridges are inset within the sheet."""
    w,h,d=size
    pt=V(center)
    p.draw(name,pt,(w-2,h-1,d-2),CUT,r,solid=True)
    for s in (-1,1):
        p.draw('Paper facing',pt+r@V((0,s*(h/2-.34),0)),(w,.68,d),PAPER,r)
        for axis,length,outward in [(0,w,d),(2,d,w)]:
            n=max(1,round(length/flute))*2
            def edge(j):
                v=V(((j/n-.5)*length,(-1)**j*(h/2-.61),s*(outward/2-.4)))
                return pt+r@(v if axis==0 else v[::-1])
            for j in range(n):
                p.bar('Flute',edge(j),edge(j+1),.64,WOOD,round=True)


def arch(p,center,angle,w,h,door=False):
    """Stack the arch, inner reveal and inset glass independently on the tangent plane."""
    frame=yaw(angle)
    def here(x,y,z):
        return V(center)+frame@V((x,y,z))
    def face(label,x,y,z,xsize,ysize,d,c):
        p.draw(label,here(x,y,z),(xsize,ysize,d),c,frame)
    def layer(label,width,base,z,depth,c):
        spring=h-w/2
        face(label,0,(base+spring)/2,z,width,spring-base,depth,c)
        p.draw(label,here(0,spring,z),(depth,width,width),c,frame@yaw(-pi/2),kind=2)
    layer('Arched casing',w,0,-.75,5,NAVY)
    if door:
        layer('Shadow gap',w-8,.6,1.55,1.02,INK)
        layer('Door panels',w-11,.8,2.13,.95,'353457')
        face('Door seam',0,(h-5.5)/2,2.72,1.35,h-5.5,.64,INK)
        for s in (-1,1):
            for x in [4.4,17.61]:
                face('Inset molding',x*s,17.8,2.75,.72,27,.42,EDGE)
            face('Inset molding',11*s,4.62,2.75,13.98,.74,.42,EDGE)
            arc=[here(s*(4.12+13.75*cos(j*pi/10)),31.2+13.78*sin(j*pi/10),2.75) for j in range(6)]
            for a,b in zip(arc,arc[1:]):
                p.bar('Inset molding',a,b,.76,EDGE,round=True)
        p.bar('Knob stem',here(7.5,21,2.74),here(7.5,21,5),3.7,CUT,round=True)
        p.ball('Brass handle',here(7.5,21,5.91),3.98,GOLD,metal=True)
    else:
        layer('Window inset',w-5.65,3.54,1.64,.93,INK)
        layer('Warm glass',w-7.22,4.3,2.19,.59,LIGHT)
        face('Mullion',0,h/2+.35,2.67,1.77,h-6.9,.58,NAVY)
        face('Transom',0,h-w/2,2.72,w-6.42,1.62,.63,NAVY)


def gallery(p):
    x,_,z=ORIGIN
    # One exposed surface per side. Keep the core and corrugation inside the skins.
    p.disc('Fluted gallery',x,91,z,92,5,CUT,solid=True)
    for h in (90,96):p.disc('Card facing',x,h,z,93,1,PAPER,solid=True)
    def point(t,r,y):
        return ORIGIN+yaw(t)@V((0,y,r))
    for j in range(112):
        p.bar('View deck flute',point(tau*j/112,92.54,91.28 if j%2 else 95.72),
              point(tau*(j+1)/112,92.54,95.72 if j%2 else 91.28),.94,PAPER,round=True)
    n=12
    for j in range(n):
        t=(j+.46)*tau/n
        p.draw('Post',point(t,88,109.5),(5.51,25,5.51),WOOD,yaw(t),solid=True)
        p.draw('Cap',point(t,88,123.5),(7.12,4,7.12),PAPER,yaw(t))
        if j==n-2:continue
        for y in (105,117):
            for k in range(2):
                a=t+pi*k/n
                p.bar('Rail',point(a,88,y),point(a+pi/n,88,y),3.34,NAVY,round=True,solid=True)


def dome(p):
    """The shutter moves on parallel tracks. Slice perpendicular to them so its width stays constant."""
    az=yaw(.66)
    base=ORIGIN+V((0,173,0))
    def world(pos):return base+az@V(pos)
    def rib(name,pts,width,c):
        for a,b in zip(pts,pts[1:]):
            p.bar(name,world(a),world(b),width,c)
    p.disc('Rotating plinth',6,162,-5,80.2,11,NAVY,solid=True)
    p.disc('Inner floor',6,172.8,-5,74,.48,INK,solid=True)
    # Trapezoids between constant-X hoops. Match the sloped strips with two right wedges each.
    n=12
    stations=(0,26.5,44,58,68,73.1,75)
    d=pi/n
    for side in (-1,1):
        for j,(u,v) in enumerate(zip(stations,stations[1:])):
            a=sqrt(75**2-u*u)
            b=sqrt(max(0,75**2-v*v))
            for i in range(5 if not j else 0,n):
                t=d*(i+.5)
                ray=V((0,sin(t),cos(t)))
                tangent=V((0,cos(t),-sin(t)))
                across=V((side*(v-u),0.,0.))+ray*((b-a)*cos(d/2))
                length=np.linalg.norm(across)
                across/=length
                normal=np.cross(across,tangent)
                wide,narrow=a*sin(d/2),b*sin(d/2)
                mid=V((side*(u+v)/2,0,0))+ray*((a+b)*.5*cos(d/2))
                col=['787EAB','9199C3','9BA4C9','A7B1D6','BAC3E1','C6CDE5'][min(i,n-1-i)]
                if narrow>.01:
                    p.draw('Dome panel',world(mid),(length,2*narrow,1.81),col,
                           az@np.column_stack((across,tangent,normal)),solid=True)
                if wide-narrow<.01:continue
                for s in (-1,1):
                    axes=np.column_stack((s*normal,s*tangent,-across))
                    p.draw('Dome taper',world(mid+tangent*(s*(wide+narrow)/2)),
                           (1.81,wide-narrow,length),col,az@axes,kind=3,solid=True)
        # The edge of the open shutter is a real raised arch, with return faces inside it.
        pts=[(side*26.5,72.15*sin(i*d),72.15*cos(i*d)) for i in range(n+1)]
        rib('Sliding rail',pts,5.4,CREAM)
        for i in range(5):
            t=d*(i+.5)
            p.draw('Interior return',world((side*26.5,59.1*sin(t),59.1*cos(t))),
                   (1.9,18.8,23.2),NAVY,az@pitch(-t))
        for bearing in (1.,1.54,2.06):
            # Ribs converge toward the spine on the uncut sides.
            pts=[]
            for i in range(8):
                a=i*pi/14
                f=V((0,76.24*sin(a),76.24*cos(a)))
                point=yaw(side*bearing)@f
                if abs(point[0])>=25.5:pts.append(point)
            rib('Dome rib',pts,4.43,CREAM)
    p.draw('Shutter lintel',world((0,69.4,19.1)),(54,4.21,4.23),FOIL,az)
    p.draw('Shutter sill',world((0,1.5,70.22)),(55,4,4.22),FOIL,az)
    p.draw('Shadow return',world((0,33.88,7)),(53,67.76,2.43),INK,az,solid=True)
    # Side-on sight line. The gimbal and axle stay visible through the opening.
    p.draw('Telescope yoke',world((0,13,43)),(20,26,20),NAVY,az,solid=True)
    p.bar('Brass pivot',world((-15.1,22.5,43)),world((15.1,22.5,43)),13.6,GOLD,round=True,metal=True)
    for s in (-1,1):
        p.bar('Pivot cap',world((15.1*s,22.5,43)),world((16*s,22.5,43)),6.51,'D08D19',round=True)
    def along(v):
        return world(V((0,26,43))+pitch(-pi/6)@V((0,0,v)))
    for a,b,r,c in [
            (-29,18,13.82,NAVY),(18,26,15.55,GOLD),(26,37,14.6,NAVY),
            (37,51,15.71,CREAM),(51,59,16.8,'D88A17'),(59,73,16.5,CREAM),
            (73,82,19,NAVY),(82,82.7,16.52,INK),(82.7,83.1,14.6,'085677')]:
        p.bar('Telescope',along(a),along(b),r*2,c,round=True,solid=b-a>5,metal=c in (GOLD,'D88A17'))
    glass=az@pitch(-pi/6)
    for x,y,r in [(-5.72,5.39,4.42),(5.19,-5.1,3.11)]:
        p.draw('Lens reflection',along(83.37)+glass@V((x,y,0)),(.67,2*r,1.75*r),'65DBFA',
               glass@yaw(pi/2),kind=2)


def observatory(p):
    board(p,'Base',(0,2.5,0),(260,5,180))
    x,_,z=ORIGIN
    p.disc('Kraft drum',x,5,z,76,158,KRAFT,solid=True)
    p.disc('Foot',x,5,z,77,14,NAVY,solid=True)
    gallery(p)
    for j in range(6):
        a=j*tau/6
        arch(p,ORIGIN+yaw(a)@(0,114,76),a,31,34)
    for j in (-2,-1,1,2,3):
        a=j*.77 if abs(j)<3 else pi
        if j==-2:a=-2.28  # clear the annex
        arch(p,ORIGIN+yaw(a)@(0,42,76),a,31,34)
    arch(p,(x,24,z+76),0,55,58,True)
    for j in range(3):
        board(p,'Stair',(x,8.5+j*7,72-j*2.5),(75-6*j,7,34-5*j))
    # The annex slopes outward. Its inner end disappears into the drum.
    p.draw('Annex',(-92,40,-6),(53,70,69),WOOD,solid=True)
    p.draw('Plinth',(-92,10,-6),(54,10,70),NAVY,solid=True)
    slope=roll(.31)
    p.draw('Roof infill',(-92,83.5,-6),(69,17,53),KRAFT,yaw(pi/2),3,solid=True)
    p.draw('Annex roof',(-92,92,-6),(58,5,74),NAVY,slope,solid=True)
    arch(p,(-92,30,28.5),0,29,34)
    arch(p,(-118.5,30,-6),-pi/2,28,34)
    for i in range(5):
        r=slope@yaw(i*tau/5)
        p.draw('Star point',V((-92,96,-6))+r@(0,0,5),(8,2,13),GOLD,r)
    # Ladder foot sits on the tray with the top against the open rail bay.
    bearing=yaw(-1.04*tau/12)
    base=ORIGIN+bearing@(0,5,106)
    r=bearing@pitch(-pi/18)
    for s in (-1,1):
        p.draw('Stile',base+r@(9*s,54,0),(3,108,6),PAPER,r,solid=True)
    for j in range(7):
        p.draw('Rung',base+r@(0,12+j*13,0),(18,3.5,4.5),WOOD,r)
    chart=V((83,5,64))
    tilt=yaw(.24)@pitch(.19)
    p.draw('Sky map',chart+tilt@(0,3.8,0),(43,1.1,29),CREAM,tilt)
    p.draw('Night sky',chart+tilt@(0,4.5,0),(39,.4,26),NAVY,tilt)
    for s in (-1,1):
        p.draw('Rolled scroll',chart+tilt@(s*20,4,0),(30,5.8,5.8),PAPER,tilt@yaw(pi/2),2)
    points=[(-14,-6),(-10,2),(-5,1),(0,7),(6,-3),(9,-8),(14,0)]
    for j,(u,v) in enumerate(points):
        q=chart+tilt@(u,5,v)
        p.ball('Star',q,1.05,LIGHT)
        if j:p.bar('Constellation',prev,q,.38,CREAM)
        prev=q
    dome(p)
