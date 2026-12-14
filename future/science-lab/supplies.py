"""School supplies for the measured conservatory and radio projects."""
from parts import V, yaw, basis, I
from north import roll
from math import pi

def pencil(p,base,tip,width):
    a,b=V(base),V(tip)
    def point(t):return a+(b-a)*t
    for start,end,scale,c in ((0,.105,1,'F67586'),(.105,.2,1.04,'C8D1CB'),(.12,.14,1.08,'899594'),
                              (.17,.19,1.08,'899594'),(.2,.844,1,'FFAD0C')):
        p.bar('School pencil',point(start),point(end),width*scale,c,round=True,solid=start==.2)
    for s in (-1,1):
        off=V([0,0,s*width*.49])
        p.bar('Yellow lacquer',point(.202)+off,point(.84)+off,width*.3,'FFD42A',depth=width*.08)
    for j in range(9):
        start=.844+.156*j/9
        p.bar('Graphite' if j>=6 else 'Sharpened cedar',point(start),point(start+.156/9),
              width*(9-j)/9,'272330' if j>=6 else 'FFD18B',round=True)

def ruler(p,x,y,z,angle,length,width):
    a=roll(angle)
    origin=V([x,y,z])
    p.draw('Ruler',origin,(length,width,3),'F6BD66',a)
    p.draw('Boxwood edge',origin+a@[0,width*.41,1.56],(length,.7,.2),'FFE9AD',a)
    count=int(length/3.6)
    for j in range(1,count):
        h=width*(.63 if j%5==0 else .38 if not j%2 else .23)
        p.draw('Graduation',origin+a@[(j/count-.5)*length,(h-width)*.5,1.59],(.85,h,.24),'3E2517',a)

def book(p,x,y,z,w,h,d,c,cover=1.4):
    p.draw('Page block',(x,y+h/2,z),(w-3,h-cover*2,d-2),'FFE6B6',solid=True)
    for dy in (cover*.5,h-cover*.5):
        p.draw('Cloth cover',(x,y+dy,z),(w,cover,d),c,solid=True)
    for side in (-1,1):
        for k in range(1,4):
            p.draw('Paper edges',(x+side*(w/2-1.44),y+cover+(h-cover*2)*k/4,z),(.23,.35,d-2),'CF905D')
        p.draw('Book spine',(x,y+h/2,z+side*(d*.5-.45)),(w-1,h-cover*2,1.2),c)
        for k in [-1,1]:
            p.draw('Spine band',(x+k*(w/2-7),y+h/2,z+side*(d*.5+.24)),(2.4,h-cover*2,.28),'FFD17D')

def tape(p,point,angle,w=14,h=6):
    p.draw('Masking tape',point,(w,h,.5),'FFE5B1',roll(angle),fade=.16)
