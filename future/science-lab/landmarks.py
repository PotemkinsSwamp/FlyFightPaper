"""Cross-lane bridges, resting on the edges of the north and volcano benches."""
from parts import *
from layout import MAGNET

BOLTS=[(0,140,0),(0,80,-290),(MAGNET[0],180,MAGNET[1]),(990,200,0),(-990,200,40),(0,160,700)]

def bridges(m):
    m.group('Textbook crossings')
    # Continuous backing and two bearers sit on the facing counter edges.
    for side in [-1,1]:
        x,z=side*608,-side*270
        m.part('Book bridge deck',(x,111,z),(60,6,250),OAK)
        for a in [-23,23]:
            m.part('Rail',(x+a,103,z),(6,10,240),WOOD)
        for k,c in enumerate((BLUE,GREEN,GOLD,RED,'34AFAF')):
            b=z+(k-2)*48
            m.part('Paper block',(x,123,b),(57,15,46),WHITE)
            m.part('Cloth spine',(x-side*29,123,b),(4,18,47),c)
            for h in [115,131]:
                m.part('Book cover',(x,h,b),(62,2,47),c)
            for j in [-15,15]:
                m.part('Spine foil',(x-side*31,123,b+j),(1,16,1.7),GOLD,solid=False)
            m.part('School label',(x,132.2,b),(25,.6,12),WHITE,solid=False)
            for j in [-3,0,3]:
                m.part('Title',(x,132.6,b+j),(17,.4,.7),INK,solid=False)
    m.group('Maple ruler')
    # Span from a stack of books to a smaller one. The ruler clears the hut,
    # and stops before the dish stack instead of spearing either roof.
    a,b=V([-297.,215.,-416.]),V([-297.,152.,-174.])
    rot=basis(b-a)
    L=np.linalg.norm(b-a)
    for p in [a,b]:
        y=108
        n=6 if p is a else 2
        dy=(p[1]-y-4)/n
        for k in range(n):
            c=[BLUE,GOLD,'A3474C',GREEN,'2F475B','9D632B'][k]
            u=p[0]+2*math.sin(2*k)
            m.part('Pages',(u,y+dy/2,p[2]),(39,dy-2,39),'F4E2BE',yaw(.08*math.sin(k)))
            m.part('Spine',(u-20,y+dy/2,p[2]),(3,dy,41),c)
            for h in [1,dy-1]:
                m.part('Cover',(u,y+h,p[2]),(42,2,42),c,yaw(.08*math.sin(k)))
            y+=dy
    def wood(k,x,y,z,w,h,d,c,solid=False):
        m.part(k,(a+b)/2+rot@[x,y,z],(w,h,d),c,rot,solid=solid)
    wood('Ruler',0,0,0,L+12,6,30,'E6AF56',True)
    wood('Edge strip',0,3,-13,L+12,.45,3,'A76526')
    wood('Steel inset',0,3,14,L+12,.6,2,METAL)
    for j in range(61):
        d=10 if j%10==0 else 7 if j%5==0 else 4
        wood('Graduation',(j-30)*L/60,3.15,12-d/2,1 if j%5==0 else .58,.38,d,INK)
    for x in [-L*.46,L*.46]:
        wood('Masking tape',x,3.3,0,8,.65,31,'FFF0CB')
        for s in [-1,1]:wood('Folded tape',x,-1,s*15.2,8,8,1,'F9E6BE')
    m.group('Rubber hose')
    for z in [-407,-173]:
        m.cyl('Socket',295,108,z,16,7,INK)
        m.cyl('Spigot',295,115,z,10,34,METAL)
        m.cyl('Ferrule',295,141,z,13,13,'CC8838')
        for y in [141,151]:m.cyl('Hose clamp',295,y,z,14,3,'F9BB5B')
    for j in range(25):
        t=j*math.pi/24
        p=V([295.,149+117*math.sin(t),-290-117*math.cos(t)])
        if j:
            m.beam('Amber rubber',prev,p,17,17,'E86C23',round=True)
            if j%4==2:
                m.part('Reinforcement',(prev+p)/2,(5,18,18),'B74420',basis(p-prev),2,solid=False)
        m.sphere('Curved joint',p,8.5,'E86C23',solid=False)
        prev=p
