"""Habitat from Tripo cage v2, with the dish replaced by a through hole."""
from parts import *
from layout import TABLE, CAGE_Z, CAGE_RISE

def cage(m):
    m.group('Habitat table')
    x,z=-450,CAGE_Z
    # Four counter sections and a collar leave a true opening through the top.
    for side in (-1,1):
        m.part('Bench wing',(x+side*84,TABLE-6,z),(122,12,164),TOP)
        m.part('Bench return',(x,TABLE-6,z+52.5*side),(46,12,59),TOP)
        m.part('Apron',(x,TABLE-19,z+73*side),(268,14,8),OAK)
        for end in (-1,1):
            a,b=x+side*127,z+end*67
            m.part('Oak post',(a,TABLE/2-3,b),(17,TABLE-18,17),WOOD)
            m.part('Rubber foot',(a,3,b),(18,6,18),INK)
        m.part('Foot rail',(x+side*127,43,z),(9,8,142),OAK)
    m.ring('Pipe flange',(x,TABLE-12,z),22,4,METAL,n=24)
    with m.raised(CAGE_RISE):
        tray(m)

def tray(m):
    m.group('Habitat')
    # 280 x 125 tray centered on the tube opening, clear above and below.
    x,z=-450,CAGE_Z
    blue='2386C4'
    for side in (-1,1):
        m.part('Blue tray',(x+side*80,62,z),(116,7,124),blue)
        m.part('Litter',(x+side*80,66,z),(116,5,120),'D9A854')
        m.part('Blue tray',(x,62,z+side*43),(44,7,38),blue)
        m.part('Litter',(x,66,z+side*42),(44,5,36),'D9A854')
        for s in (-1,1):
            m.part('Rounded bedding',(x+s*20,66,z+side*20),(12,5,17),
                   'D9A854',yaw(-side*s*math.pi/4),solid=False)
        for y,h,c,t in [(65,13,blue,4),(72,3,'49ABE3',6)]:
            m.part('Tray edge',(x+side*138,y,z),(t,h,125),c)
            m.part('Tray edge',(x,y,z+side*60.5),(280,h,t),c)
        for a in [-136,-38,38,136]:
            m.cyl('Wire post',x+a,72,z+side*60,1.5,79,WHITE,solid=False)
        for j in range(11):
            y=75+j*7.5
            m.beam('Wire',(x-136,y,z+side*60),(x+136,y,z+side*60),1.2,1.2,WHITE,True,solid=False)
            m.beam('Wire',(x+side*136,y,z-60),(x+side*136,y,z+60),1.2,1.2,WHITE,True,solid=False)
        # One transparent collision face per side, never a roof.
        m.part('Wall',(x,y-40,z+side*60),(274,78,1),GLASS,alpha=1)
        m.part('Wall',(x+side*136,y-40,z),(1,78,120),GLASS,alpha=1)
    for j in range(206):
        # Evenly scattered wood chips, clipped away from the actual hole.
        dx,dz=(j*71%263)-131,(j*37%109)-54
        if math.hypot(dx,dz)>31:
            m.part('Wood shaving',(x+dx,69+(j%3)*.36,z+dz),(6+j%7,1.25,2+j%4),
                   ['EAC874','F7CD73','B78036','F6DB9A','D8A64F'][j%5],yaw(j*2.4),solid=False)
    # Small rocket shelter at left, center passage open.
    x,z=-546,CAGE_Z-3
    for s in (-1,1):
        m.part('House',(x+24*s,82,z),(14,28,54),WOOD)
        m.part('Red tape',(x+24*s,82,z),(15,5,55),RED,solid=False)
    m.part('Interior',(x,84,z-25),(57,31,5),OAK)
    m.part('Roof',(x,98,z),(59,11,51),WOOD)
    for j in range(4):
        m.part('Rounded eave',(x,105+j*4,z),(55-6*j,5,50-5*j),WOOD)
    m.cyl('Hatch',x,120,z,15,4,BLUE)
    m.sphere('Dome',(x,123,z),10,WHITE)
    for j in range(9):
        t=j*math.pi/8
        m.part('Door arch',(x+17*math.cos(t),88+14*math.sin(t),z+27),(5,7,4),'F4C078',
               V([[math.cos(t),-math.sin(t),0],[math.sin(t),math.cos(t),0],[0,0,1]]),solid=False)
    m.ring('Porthole',(x+32,96,z+6),7,3,BLUE,'x',12,solid=False)
    for j in range(4):
        m.sphere('Rivet',(x+34,96+7*math.sin(j*math.pi/2),z+6+7*math.cos(j*math.pi/2)),1.5,GOLD,solid=False)
    fin=m.part('Rocket fin',(x-12,130,z-10),(11,23,27),'FFD69F',yaw(-math.pi/2))
    fin.set('class','WedgePart')
    props=fin.find('Properties')
    props.remove(props.find('token[@name="shape"]'))
    for j in range(8):
        m.sphere('Dome stud',(x+14*math.sin(j*.7854),123,z+14*math.cos(j*.7854)),2,GOLD,solid=False)
    # Red wheel with yellow tread and blue spokes.
    x,z=-365,CAGE_Z-19
    m.part('Foot',(x,72,z),(57,7,35),BLUE)
    m.beam('Stand',(x,102,z-15),(x-24,74,z-15),6,8,GREEN)
    m.beam('Stand',(x,102,z-15),(x+24,74,z-15),6,8,GREEN)
    for s in (-1,1):
        m.ring('Wheel edge',(x,102,z+s*10),28,4,RED,'z',24)
    for j in range(20):
        t=j*math.tau/20
        m.beam('Tread',(x+27*math.cos(t),102+27*math.sin(t),z-10),
               (x+27*math.cos(t),102+27*math.sin(t),z+10),4,5,GOLD)
        if j<10 and j%2==0:
            a=t+.38
            m.beam('Wheel spoke',(x-27*math.cos(a),102-27*math.sin(a),z),
                   (x+27*math.cos(a),102+27*math.sin(a),z),3,3,BLUE)
    m.beam('Axle',(x,102,z-17),(x,102,z+8),11,11,GOLD,True)
    x,z=-325,CAGE_Z+18
    m.cyl('Water bottle',x,96,z,7,35,GLASS,alpha=.25)
    for h,c in [(96,RED),(110,RED),(131,BLUE)]:
        m.cyl('Bottle strap',x,h,z,8,4,c)
    m.beam('Spout',(x,98,z),(x-9,88,z),3,3,METAL,True)
