"""Radio Club. All dimensions are in the approved 260 by 180 tray coordinates."""
from math import pi, tau, cos, sin, sqrt
from parts import V, yaw
from north import pitch, roll
from supplies import book,pencil,tape

CREAM,IVORY,HONEY,TRIM,BRASS='FFE1A6','FFF0C7','EBB563','A86625','ECA637'
CARMINE,RED,DARK,EDGE='A31A23','D52728','511C27','771F1B'
TEAL,AQUA,TAN,WOOD='167E78','269B91','DEA257','935026'
INK,NAVY,BLUE,BACK='191827','0D284C','295589','382D29'
STEEL,CHROME,ORANGE='918C89','D9D5C9','FFB836'

def circle(p,name,x,y,z,r,d,c,**kw):
    p.draw(name,(x,y,z),(d,2*r,2*r),c,yaw(pi/2),2,**kw)

def ring(p,name,x,y,z,r,w,d,c,n=40):
    for i in range(n):
        a=tau*i/n
        p.draw(name,(x+r*cos(a),y+r*sin(a),z),(w,(r+w*.5)*tau/n+.16,d),c,roll(a))

def rounded(p,name,x,y,z,w,h,d,r,c,solid=False):
    # Extrusion with rounded corners. All faces have the same depth.
    p.draw(name,(x,y,z),(w-r*2,h,d),c,solid=solid)
    for s in [-1,1]:
        px=x+s*(w-r)*.5
        p.draw(name,(px,y,z),(r,h-2*r,d),c,solid=solid)
        for t in [-1,1]:
            circle(p,name,x+s*(w/2-r),y+t*(h/2-r),z,r,d,c,solid=solid)

def corrugation(p):
    for y in (.5,4.6):
        p.draw('Kraft skin',(0,y,0),(260,1,180),'DC9B53',solid=True)
    p.draw('Fiber core',(0,2.55,0),(255,3.2,175),'773D1F',solid=True)
    for s in [-1,1]:
        for k in range(64):
            h=(1.04,4.06) if k%2==0 else (4.06,1.04)
            a=-130+k*260/64
            p.bar('Flute',(a,h[0],89*s),(a+260/64,h[1],89*s),.64,'F1BD77',depth=1.6)
        for k in range(44):
            a=-90+k*180/44
            h=(1.04,4.06) if k%2==0 else (4.06,1.04)
            p.bar('Fold',(129*s,h[0],a),(129*s,h[1],a+180/44),.7,'F1BD77',depth=1.6)

def lobby(p):
    for y,h,c in [(5,20,'CE3529'),(25,37,'1C5A96'),(62,22,'209450')]:
        book(p,0,y,-9,226,h,97,c,2)
    for s in (-1,1):
        pencil(p,(98*s,5,42),(98*s,91,42),13)
    for y in (23,63):
        p.draw('Trim',(0,y,41),(180,3,3),TEAL)
    def window(x,z,a,w=33):
        def panel(what,u,y,v,size,col):
            p.draw(what,V([x,y,z])+a@V([u,0,v]),size,col,a)
        panel('Casing',0,42,1,(w+5,34,2),WOOD)
        panel('Lit paper',0,42,2,(w,29,1),'FFD363')
        for j in [-1,1]:
            panel('Vertical trim',j*w/6,42,3,(1.7,30,2),WOOD)
            panel('Jamb',j*(w*.5+.5),42,3,(1.9,32,2),TRIM)
        panel('Sash',0,42,3,(w,1.7,2),WOOD)
        panel('Sill',0,25,3,(w+8,3.5,6),TEAL)
        panel('Eyebrow',0,59,2,(w+6,2,4),HONEY)
    for s in [-1,1]:
        window(s*66,39.5,yaw(0))
        for z in [-33,3]:window(111*s,z,yaw(s*pi/2),26)
    for x in [-78,-27,27,78]:window(x,-57.5,yaw(pi))
    p.draw('Entrance',(0,40,42),(61,52,8),TEAL)
    for side in (-1,1):
        pencil(p,(side*38,9,46),(side*38,80,46),9)
    for s in [-1,1]:
        p.draw('Door',(s*12,40,47),(23,44,3),EDGE)
        p.draw('Inset',(s*12,45,49),(17,21,1),'FFCA4B')
        p.draw('Panel',(s*12,27.5,49),(17,9,1),CARMINE)
        p.draw('Handle',(s*3,36,51),(2,8,3),BRASS,metal=True)
    for k in range(4):
        p.draw('Folded step',(0,7+k*4,65-k*4),(73,4,39-k*8),'FFBF18',solid=True)
        p.draw('Step lip',(0,8.5+k*4,84-k*8),(73,1.4,2.2),CREAM)
    for s in [-1,1]:
        for k in range(4):
            p.draw('Stair cheek',(s*42,10+2*k,81-9*k),(10,10+4*k,9),HONEY,solid=True)
        for k in [0,1]:
            p.bar('Rail foot',(s*42,14+10*k,81-27*k),(s*42,29+11*k,81-27*k),2.9,BRASS,round=True,metal=True)
        p.bar('Brass rail',(s*42,29,81),(s*42,40,54),3.4,BRASS,round=True,metal=True)
        p.bar('Return',(s*42,40,54),(s*42,40,42),3.4,BRASS,round=True,metal=True)
    for x,w,c in [(-52,9,CARMINE),(-45,5,CREAM),(-38,9,CARMINE),(-31,5,CREAM),(0,57,CARMINE),
                  (31,5,CREAM),(38,9,CARMINE),(45,5,CREAM),(52,9,CARMINE)]:
        for i in range(7):
            a=(i+.5)*pi/14
            p.draw('Striped canopy',(x,56+16*cos(a),46+22*sin(a)),(w,2,5.2),c,pitch(.165*i+.09))
        p.draw('Valance',(x,54,68),(w,6,2),c)
    for j in range(-2,3):
        p.draw('Deco fan',(j*13,79-abs(j)*2,44),(22,15-abs(j)*2,6),HONEY,roll(-j*.17))
    p.draw('Badge',(0,82,48),(38,23,4),CREAM)
    p.draw('Badge inset',(0,82,50),(33,19,2),TAN)
    for y,x,w,h,a in [(88,1,7,12,-.48),(82,0,13,5,0),(76,-.5,5,13,-.66)]:
        p.draw('Lightning emblem',(x,y,52),(w,h,2), 'FFD21E',roll(a))

def receiver(p):
    rounded(p,'Bakelite',0,138,-9,201,108,76,18,RED,True)
    rounded(p,'Case seam',0,138,-38,202,109,2,19,EDGE)
    rounded(p,'Face rim',0,138,28,202,109,3,19,CARMINE)
    rounded(p,'Face',0,138,30,199,105,3,17,RED)
    # Exposed fluting between two sheets of red card.
    for s in (-1,1):
        p.draw('Cut edge',(0,138+s*51,31.8),(167,5.2,1),'77401B')
        for j in range(44):
            x=-83+j*3.75
            p.bar('Corrugation',(x,138+s*51+2*(-1)**j,32.6),
                  (x+3.75,138+s*51-2*(-1)**j,32.6),.96,'FFD68A')
        for i in range(18):
            p.bar('Side flutes',(s*98,104+i*3.75,31.6),(s*98,104+(i+1)*3.75,31.6),
                  2.6,TRIM if i%2 else CREAM)
    x,y=-49,139
    circle(p,'Black paper',x,y,33,41,4,INK)
    ring(p,'Card speaker',x,y,37,40,6,10,'BD7430')
    ring(p,'Cut edge',x,y,42,42,1.8,1,'FFE2A3')
    ring(p,'Inside edge',x,y,42,36.8,1.7,1,'FFC469')
    for i in range(60):
        def pt(j):
            a=tau*j/60
            r=39.5+2*(-1)**j
            return x+r*cos(a),y+r*sin(a),42.75
        p.bar('Fluting',pt(i),pt(i+1),1.05,'FFDE96')
    for i in [-1,0,1]:
        w=74-5*abs(i)
        rounded(p,'Craft stick',x,y+i*16,45,w+7,6.6,3.6,3.2,'FFCF8B')
        p.draw('Grain',(x,y+i*16+1.4,46.9),(w-4,.54,.25),'E7A967')
    rounded(p,'Index card',40,154,34,89,30,4,4,IVORY)
    for h in (146,153,160):
        p.draw('Ruled line',(40,h,36.25),(84,.7,.3),'91C7E1')
    p.draw('Marker',(40,150,36.6),(75,3,1),BLUE)
    for j in range(-3,4):
        h=12 if j%2 else 8
        p.draw('Scale',(40+j*12,150+h/2,36.8),(1.8,h,1),BLUE)
    p.draw('Pointer',(51,154,38),(3,20,1.6),'F53325',roll(-.28))
    for j in (-1,1):tape(p,(40+j*42,166,37),-j*.66,19,7)
    for x in [19,62]:
        cap='FFC518' if x==19 else '1679EE'
        circle(p,'Recess',x,120,35,14,7,TRIM)
        circle(p,'Bottle cap',x,120,44,13,13,cap)
        for i in range(24):
            a=tau*i/24
            p.draw('Dial rib',(x+12.7*cos(a),120+12.7*sin(a),45),(1,1.5,11),'F29102' if x==19 else '154BBB',roll(a))
        circle(p,'Cap',x,120,51,12,2,cap)
        circle(p,'Inset',x,120,52,10,1,cap)
        p.draw('Indicator',(x,128,52.7),(1.7,5,.5),cap)
    # Rear service plate with vents, slotted screws, battery flap and feet.
    rounded(p,'Service panel',0,138,-48,171,81,4,10,CARMINE)
    for j in range(6):
        for s in [-1,1]:
            p.draw('Vent',(s*35,169-j*6,-50),(59,3,1),DARK)
            p.draw('Vent lower edge',(s*35,167-j*6,-50.6),(59,1,.8),'ED4B32')
    rounded(p,'Hatch',0,114,-51,93,22,3,4,EDGE)
    rounded(p,'Battery cover',0,114,-53,90,20,2,3,RED)
    p.draw('Latch',(0,122,-55),(13,4,2),DARK)
    for s in [-1,1]:
        for t in [-1,1]:
            circle(p,'Screw',s*77,138+t*31,-51,3,2,STEEL)
            p.draw('Slot',(s*77,138+t*31,-52),(4,.8,1),BACK,roll(.45*s))
    # Coiled return cable and ferrules.
    p.bar('Socket',(99,118,-3),(107,118,-3),19,STEEL,round=True,metal=True)
    p.bar('Socket ring',(107,118,-3),(110,118,-3),11,BACK,round=True)
    def wire(t):return (109+14*sin(t*pi),118-34*t,-3+7*sin(t*pi))
    for j in range(26):
        p.bar('Braid',wire(j/26),wire((j+1)/26),5.7 if j%2 else 6.3,IVORY if j%2 else 'EF4942',round=True)
    p.disc('Ferrule',109,84,-3,5,4,STEEL)

def aerial(p):
    for s in [-1,1]:
        x=-10+s*37
        p.draw('Handle foot',(x,194,-6),(19,4,16),'D59C5D')
        p.draw('Folded tab',(x,203,-6),(10,20,12),'FFE3A5',solid=True)
        tape(p,(x,211,1),.19*s,11,13)
    pencil(p,(43,214,-6),(-63,214,-6),13)
    x,z=67,-7
    for i in range(3):
        y,r=193+i*30,16-5.5*i
        p.draw('Aerial belt',(x,y,z),(2*r+4,6,2*r+4),CARMINE)
        if i==2:break
        for j in range(4):
            a=yaw(pi*.5*j)
            def at(t,h):return V([x,y,z])+a@V([t*(r-5.5*h),30*h,r-5.5*h])
            for k in range(6):
                p.bar('Striped straw',at(1,k/6),at(1,(k+1)/6),5,IVORY if k%2 else 'F13735',round=True)
            for s in [-1,1]:
                p.bar('Cross brace',at(s,0),at(-s,1),2,IVORY)
    p.disc('Drinking straw',x,256,z,4,19,IVORY)
    for s in [-1,1]:
        y=260-s*9
        for i in range(7):
            p.bar('Crossarm',(x+s*i*4.85,y,z),(x+s*(i+1)*4.85,y,z),3.6,IVORY if i%2 else RED,round=True)
        for k in range(3):
            px=x+s*(12+k*10)
            p.disc('Element',px,y-6,z,1.65,12,IVORY)
    p.disc('Beacon base',x,272,z,6,5,CHROME)
    p.ball('Red beacon',(x,281,z),6,RED)

def radio(p):
    corrugation(p)
    lobby(p)
    receiver(p)
    aerial(p)
