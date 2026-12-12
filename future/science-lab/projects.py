"""Four science fair projects on their own lab islands."""
from math import pi,sin,cos,tau
from parts import V, yaw
from room import TOP
from layout import RISE
from north import Project, roll, pitch

PAPER,INK,MAPLE,RED,TEAL,BLUE,GOLD,STEEL='FFF2C9','20365B','DA9958','D94232','0E9D90','2875B7','FFBD21','B4C7C5'

def base(p,x,w,d):
    p.draw('Double cardboard',(x,2,0),(w,4,d),MAPLE,solid=True)
    p.draw('Paper surface',(x,4,0),(w-1,.8,d-1),PAPER)
    for s in [-1,1]:
        for j in range(-3,4):
            p.draw('Fluting',(x+j*w/8,2,s*d/2),(w/10,1,.6),'995637')

def town(p,x,z,w,d,n,c,trim):
    h=30*n
    p.draw('Carton',(x,h/2+4,z),(w,h,d),c,solid=True)
    for k in range(n):
        y=4+30*k
        p.draw('Floor band',(x,y+29,z),(w+4,3,d+4),trim)
        for j in range(4):
            a=yaw(j*pi/2)
            wide,depth=(w,d) if j%2==0 else (d,w)
            def box(label,u,v,front,dims,color):
                p.draw(label,V([x,y,z])+a@V([u,v,depth/2+front]),dims,color,a)
            count=max(1,int(wide/21))
            for i in range(count):
                u=(i-(count-1)/2)*(wide-6)/count
                if not k and not j and i==count//2:
                    box('Door frame',u,12,1,(18,24,2),trim)
                    box('Entrance',u,11,2,(13,22,2),INK)
                    box('Latch',u+4,10,3,(2,2,2),GOLD)
                    box('Stoop',u,1,5,(18,2,9),trim)
                else:
                    box('Cut paper trim',u,15,1,(15,19,2),PAPER)
                    box('Window',u,15,2,(12,16,1),INK)
                    box('Sky reflection',u-3,18,2.6,(3,6,1),'74CAD7')
                    box('Sill',u,6,2,(17,2,4),trim)

def observatory(p):
    base(p,0,238,173)
    town(p,-46,0,111,111,4,BLUE,GOLD)
    town(p,51,6,78,85,2,RED,MAPLE)
    for i in range(9):
        h=7*i
        r=(65**2-h*h)**.5
        p.disc('Dome',-46,124+h,0,r,7,('BAECEA','95CFD2')[i%2],solid=True)
    p.disc('Dome rail',-46,124,0,69,7,INK)
    p.disc('Cap',-46,187,0,31,3,STEEL)
    v=V([.55,.69,.47])
    def tube(a,b,w,c):
        pivot=V([-46,139,0])
        p.bar('Telescope',pivot+a*v,pivot+b*v,w,c,round=True,solid=True)
    for a,b,d,c in [(44,72,47,INK),(72,131,36,PAPER),(96,104,41,RED),
                    (131,149,46,INK),(149,153,42,GOLD),(153,154,36,'47CDEA')]:
        tube(a,b,d,c)
    for j in range(3):
        p.disc('Exhaust',35+j*18,65,-13,6,17+j*8,STEEL)
        p.disc('Cap',35+j*18,82+j*8,-13,8,4,INK)

def garden(p):
    base(p,0,246,175)
    town(p,-62,-8,87,97,3,'D47548',TEAL)
    p.draw('Roof garden',(-62,96,-8),(88,4,97),'725039')
    for x,z,h,r in [(-80,-18,179,28),(-44,3,226,34),(-81,18,141,21)]:
        p.bar('Stem',(x,97,z),(x,h,z),6,'46983D',round=True,solid=True)
        for s in [-1,1]:
            p.draw('Folded leaf',(x+12*s,h-43+s*9,z),(35,11,7),'8AB948',roll(.48*s),0)
        for j in range(12):
            a=j*tau/12
            p.draw('Petal',(x+r*.67*cos(a),h+r*.67*sin(a),z),(r*.92,r*.37,8),
                   GOLD if j%2 else 'F79413',roll(a),0)
        p.draw('Seed head',(x,h,z),(r,r,14),'883921',kind=0,solid=True)
        for j in range(7):
            p.ball('Seed',(x+cos(j*2.4)*r*.3,h+sin(j*2.4)*r*.3,z+6),2.2,MAPLE)
    p.draw('Greenhouse',(49,48,0),(113,87,119),'81E3D5',fade=.64,solid=True)
    for k in range(4):
        z=-60+40*k
        for s in [-1,1]:
            p.draw('Mullion',(49+s*56,48,z),(5,86,5),TEAL)
            p.bar('Rafter',(49+s*56,91,z),(49,131,z),6,TEAL)
            if k<3:
                p.draw('Skylight',(49+s*28,111,z+20),(69,2,40),'9BE0ED',roll(-s*.62),fade=.43,solid=True)
    p.draw('Ridge',(49,131,0),(8,7,125),PAPER)
    for s in [-1,1]:
        for h in [5,45,91]:p.draw('Crossbar',(49,h,60*s),(116,5,5),TEAL)
        p.draw('Rail',(49+56*s,91,0),(6,5,123),PAPER)
    for i in range(3):
        for j in [-1,0,1]:
            x,z=17+i*32,j*34
            p.disc('Pot',x,4,z,11,17,'C45B2D')
            p.disc('Rim',x,19,z,13,6,MAPLE)
            p.draw('Plant',(x,37,z),(20,34+(i+j)*6,23),'83BF38' if i else '377F36',kind=0)

def waterworks(p):
    base(p,0,242,176)
    town(p,-49,-9,109,82,3,'DB583E',MAPLE)
    for s in [-1,1]:
        p.draw('Mill roof',(-49,110,-9+s*23),(113,32,46),RED,yaw(pi if s>0 else 0),3,solid=True)
    p.draw('Ridge cap',(-49,126,-9),(116,5,5),PAPER)
    p.draw('Pond',(-48,6,59),(131,3,49),'36BBD4')
    pivot=V([-48,61,59])
    p.bar('Wheel shaft',(-48,61,24),(-48,61,82),12,INK,round=True)
    for i in range(16):
        a=tau*i/16
        def rim(t,z):return pivot+V([48*cos(t),48*sin(t),z])
        for z in [-12,12]:
            p.bar('Timber rim',rim(a,z),rim(a+tau/16,z),6,MAPLE)
            if i%2==0:p.bar('Spoke',pivot+V([0,0,z]),rim(a,z),4,'904E27')
        p.draw('Paddle',rim(a,0),(9,7,35),TEAL,roll(a))
    p.draw('Wheel',( -48,61,59),(30,100,100),'844733',yaw(pi/2),2,solid=True,fade=1)
    p.draw('Hub',(-48,61,76),(10,25,25),GOLD,yaw(pi/2),2)
    for s in (-1,1):
        for t in (-1,1):
            p.bar('Tank leg',(59+s*36,4,t*35),(59+s*28,118,t*28),8,INK,solid=True)
            p.bar('Truss',(59+s*36,9,t*35),(59-s*28,108,t*28),4,STEEL)
    p.draw('Platform',(59,117,0),(102,7,102),MAPLE,solid=True)
    p.disc('Tank',59,120,0,44,73,BLUE,solid=True)
    for y in [121,138,177,190]:p.disc('Band',59,y,0,46,4,PAPER)
    p.taper('Tank roof',59,193,0,51,2,29,RED,16,solid=True)
    p.ball('Finial',(59,222,0),6,GOLD)
    for x in [50,68]:p.bar('Ladder',(x,4,53),(x,183,46),3,STEEL)
    for y in range(12,180,12):p.draw('Step',(59,y,53-y*.04),(19,3,3),STEEL)

def radio(p):
    base(p,0,245,177)
    town(p,0,-4,207,100,2,TEAL,MAPLE)
    p.draw('Receiver',(0,115,-5),(192,100,88),'D84235',solid=True)
    p.draw('Enamel bezel',(0,115,40),(181,89,6),PAPER)
    for z in [-50,46]:
        for i in range(3):
            p.draw('Speaker',(-44,116,z+(i if z>0 else -i)),(5,82-i*9,82-i*9),
                   [MAPLE,INK,'3D5364'][i],yaw(pi/2),2)
        for j in range(-4,5):
            p.draw('Grille',(-44,116+j*7,z+(5 if z>0 else -5)),(2*(35**2-(j*7)**2)**.5,2,3),INK)
        p.draw('Display',(39,131,z),(78,34,4),INK)
        for i in range(15):
            p.draw('Scale',(6+i*4.6,135,z+(3 if z>0 else -3)),(2,12 if i%3==0 else 6,2),GOLD)
        p.draw('Needle',(52,131,z+(5 if z>0 else -5)),(3,28,2),RED)
        for x in [17,59]:
            p.draw('Dial',(x,93,z),(15,29,29),INK,yaw(pi/2),2)
            p.draw('Knob',(x,93,z),(18,23,23),GOLD,yaw(pi/2),2)
    for s in [-1,1]:
        p.draw('Grip mount',(s*47,180,0),(8,32,14),INK)
    p.draw('Handle',(0,195,0),(101,9,15),INK,solid=True)
    for i in range(3):
        a=V([74,165,-21])+V([9,41,0])*i
        p.bar('Telescopic aerial',a,a+V([9,41,0]),7-i*1.6,STEEL,round=True)
    p.ball('Aerial tip',(101,288,-21),7,RED)

SITES=[(-935,-455,'Sky observatory',observatory),(935,-455,'Seed library',garden),
       (-935,452,'Waterworks',waterworks),(935,452,'Radio club',radio)]
def projects(m):
    with m.raised(RISE):
        for x,z,name,make in SITES:
            m.group(name+' bench')
            # A shared cabinet would cut the return pipe. Span it on steel legs.
            m.part('Worktop',(x,103,z),(280,10,206),TOP)
            for s in [-1,1]:
                m.part('Apron',(x,89,z+91*s),(268,18,9),MAPLE)
                m.part('Steel rail',(x+s*124,90,z),(12,16,182),INK)
                for t in [-1,1]:
                    a,b=x+s*124,z+t*88
                    m.part('Steel leg',(a,12,b),(15,150,15),STEEL)
                    m.part('Rubber foot',(a,-65,b),(18,6,18),INK)
            make(Project(m,name,x,z,100,0 if z<0 else pi))
