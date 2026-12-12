"""Radio Club. All dimensions are in the approved 260 by 180 tray coordinates."""
from math import pi, tau, cos, sin, sqrt
from parts import V, yaw
from north import pitch, roll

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
    p.draw('Lobby',(0,44,-9),(222,78,97),TAN,solid=True)
    for y,h,w,d,c in [(12,14,226,101,TEAL),(19,2,226,102,AQUA),(69,7,227,103,TEAL),
                      (73,2,227,103,AQUA),(78,8,228,104,HONEY),(83,2,229,105,CREAM)]:
        p.draw('Cornice',(0,y,-9),(w,h,d),c)
    # Twin ribbed terracotta piers, returning around both corners.
    for s in [-1,1]:
        x=s*100
        for y,h,r,c in [(5,15,16,TEAL),(20,2,16,IVORY),(22,44,14,HONEY),(66,7,16.9,TEAL),
                        (73,2,17,AQUA),(75,10,16.5,HONEY),(85,1,16.5,CREAM)]:
            p.disc('Column',x,y,33,r,h,c,solid=h>12)
        for i in range(18):
            a=tau*i/18
            if sin(a)>-.32 or cos(a)*s>.5:
                p.disc('Flute',x+13.8*cos(a),22,33+13.8*sin(a),1.76,43,CREAM)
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
    for s in [-1,1]:
        p.draw('Door',(s*12,40,47),(23,44,3),EDGE)
        p.draw('Inset',(s*12,45,49),(17,21,1),'FFCA4B')
        p.draw('Panel',(s*12,27.5,49),(17,9,1),CARMINE)
        p.draw('Handle',(s*3,36,51),(2,8,3),BRASS,metal=True)
    for k in range(4):
        p.draw('Stone step',(0,7+k*4,65-k*4),(73,4,39-k*8),TAN,solid=True)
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
    rounded(p,'Bezel',0,138,33,181,82,5,14,CREAM)
    rounded(p,'Panel',0,138,36,177,77,2,12,'F2C47F')
    # Grille on a recessed disk, with alternating warp threads and brass lip.
    x,y=-49,139
    circle(p,'Felt',x,y,38,42,4,INK)
    for i in range(-11,12):
        length=2*sqrt(36**2-(3*i)**2)
        p.draw('Loom',(x+3*i,y,40.4),(1.45,length,1),'524645')
        p.draw('Weft',(x,y+3*i,40.8),(length,1,1),'685749')
    ring(p,'Speaker surround',x,y,41,40,6,8,BRASS)
    ring(p,'Lip',x,y,45,42,1.8,1,CREAM)
    ring(p,'Liner',x,y,45,36.8,1.7,1,TRIM)
    for i in [-1,0,1]:
        w=72-4*abs(i)
        p.draw('Slat',(x,y+i*13,46),(w,4,4),STEEL,metal=True)
        p.draw('Polish',(x,y+i*13+1,48),(w,1,1),CHROME)
        for s in (-1,1):
            circle(p,'Pin',x+w*.5*s,y+i*13,46,2.3,4,CHROME)
    rounded(p,'Tuner surround',40,154,38,89,30,5,9,IVORY)
    rounded(p,'Blue glass',40,154,41,85,26,3,7,NAVY)
    rounded(p,'Blue inlay',40,153,43,80,19,1,5,BLUE)
    p.draw('Line',(40,152,44),(68,1,1),'7DF5FB')
    for j in range(-6,7):
        h=5 if j%3 else 8
        p.draw('Tuning mark',(40+j*5.3,152+h/2,44),(1,h,1.1),'B6F4FF')
    p.draw('Red needle',(51,154,45),(2,20,1.6),RED,roll(-.19))
    for x in [19,62]:
        circle(p,'Recess',x,120,38,15,4,TRIM)
        circle(p,'Dial',x,120,44,13,13,HONEY)
        for i in range(24):
            a=tau*i/24
            p.draw('Dial rib',(x+12.7*cos(a),120+12.7*sin(a),45),(1,1.5,11),CREAM,roll(a))
        circle(p,'Cap',x,120,51,12,2,IVORY)
        circle(p,'Inset',x,120,52,10,1,HONEY)
        p.draw('Indicator',(x,128,52.7),(1.7,5,.5),TRIM)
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
        p.bar('Braid',wire(j/26),wire((j+1)/26),5.7 if j%2 else 6.3,STEEL if j%2 else BACK,round=True)
    p.disc('Ferrule',109,84,-3,5,4,STEEL)

def aerial(p):
    for s in [-1,1]:
        p.draw('Handle foot',(-10+s*46,194,-6),(21,5,18),STEEL,metal=True)
        p.bar('Stem',(-10+s*46,196,-6),(-10+s*46,204,-6),8,STEEL,round=True,metal=True)
        def pos(t):return (-10+s*(34+12*cos(t)),204+12*sin(t),-6)
        for i in range(8):
            p.bar('Chromed elbow',pos(i*pi/16),pos((i+1)*pi/16),8,CHROME,round=True,metal=True)
    p.bar('Grip',(-44,216,-6),(24,216,-6),14,TAN,round=True)
    for s in [-1,1]:
        p.bar('Grip seam',(-10+31*s,216,-6),(-10+33*s,216,-6),15,TRIM,round=True)
    x,z=67,-7
    for i in range(3):
        y,r=193+i*30,16-5.5*i
        p.draw('Aerial belt',(x,y,z),(2*r+4,6,2*r+4),CARMINE)
        if i==2:break
        for j in range(4):
            a=yaw(pi*.5*j)
            def at(t,h):return V([x,y,z])+a@V([t*(r-5.5*h),30*h,r-5.5*h])
            p.bar('Tower leg',at(1,0),at(1,1),4,RED)
            for s in [-1,1]:
                p.bar('Cross brace',at(s,0),at(-s,1),2,IVORY)
    p.disc('Lightning rod',x,256,z,4,19,STEEL,metal=True)
    for s in [-1,1]:
        y=260-s*9
        p.bar('Crossarm',(x,y,z),(x+s*34,y,z),2.1,STEEL,round=True)
        for k in range(3):
            px=x+s*(12+k*10)
            p.disc('Element',px,y-6,z,1.1,12,CHROME,metal=True)
    p.disc('Beacon base',x,272,z,6,5,CHROME)
    p.ball('Red beacon',(x,281,z),6,RED)

def radio(p):
    corrugation(p)
    lobby(p)
    receiver(p)
    aerial(p)
