"""Reusable classroom craft fixtures. All sizes are in pilot units."""
import math
from math import radians as rad, sin, cos
from town import navy, red, edge, cream, sun, wood, oak, ivory, blue, jade, ink, sky

gold='e79e32'
denim='183965'
milk='fff4da'
brick='ad2e29'
light='ffe0a2'
kraft='d69247'
slate='284469'


def offset(s,x,y,z):
    t=rad(s.yaw)
    return (s.origin[0]+x*cos(t)+z*sin(t),s.origin[1]+y,s.origin[2]+z*cos(t)-x*sin(t))


def line(s,name,a,b,width,color,depth=None,mat=272):
    # A stick, cord or ribbon lying in a local vertical plane.
    x,y,z=a
    dx,dy=b[0]-x,b[1]-y
    s.part(name,x+dx/2,y+dy/2,z,math.hypot(dx,dy)+.02,width,depth or width,color,
           (0,0,math.degrees(math.atan2(dy,dx))),mat=mat)


def triangle(s,a,b,c,color,thickness=.065):
    # Two stock Roblox wedges on the longest side. Their thick ends meet.
    def sub(p,q):return tuple(x-y for x,y in zip(p,q))
    def dot(p,q):return sum(x*y for x,y in zip(p,q))
    def norm(v):return math.sqrt(dot(v,v))
    def unit(v):return tuple(x/norm(v) for x in v)
    a,b,c=max(((a,b,c),(c,a,b),(b,c,a)),key=lambda t:norm(sub(t[1],t[0])))
    axis=unit(sub(b,a))
    m=tuple(x+d*dot(sub(c,a),axis) for x,d in zip(a,axis))
    up=unit(sub(c,m))
    for tip in (a,b):
        if norm(sub(m,tip))<.026:continue
        back=unit(sub(m,tip))
        right=tuple(up[i-2]*back[i-1]-up[i-1]*back[i-2] for i in range(3))
        axes=tuple(col[i] for i in range(3) for col in (right,up,back))
        mid=tuple((x+y)/2 for x,y in zip(c,tip))
        s.part('Flag',*mid,thickness,norm(sub(c,m)),norm(sub(m,tip)),color,axes=axes)


def art(s,key,x,y,z,w,h=None,tilt=0,floor=False):
    # A physical mounting plane with the original UIAssets artwork in Play.
    s.part('Decal|'+key,x,y,z,w,h or w,.055,ivory,(-90,0,tilt) if floor else (0,0,tilt),alpha=1)


def plaque(s,x,y,z,w,h,c,d=.23):
    s.part('Paper',x,y,z,w-h+.06,h,d,c)
    for sign in (-1,1):
        s.disc(x+sign*(w-h)*.5,y,z,h,d-.025,c,True)


def title(s,text,x,y,z,w,h,back=navy,fill=milk,offset_x=0):
    # Separate solid kraft, colored backing and paper faces with an inset ink layer.
    for dz,extra,shade in [(0,1.36,edge),(.16,1.21,kraft),(.34,.94,back),(.53,0,fill)]:
        plaque(s,x,y+dz*.17,z+dz,w+extra,h+extra,shade,.33)
    s.part('Title|'+navy+'|'+text,x+offset_x,y+.08,z+.78,w-h*.39-abs(offset_x)*2,h*.85,.045,cream,alpha=1)
    if h>3:
        for k in [-1,1]:
            s.disc(x+k*(w*.5-.58),y+.08,z+.74,.23,.12,gold,True)


def cart(s,x,y,z,k=1):
    p=s.part
    for a in [-1,1]:
        s.disc(x+a*.72*k,y-.92*k,z,.48*k,.19,navy,True)
        s.disc(x+a*.72*k,y-.92*k,z+.12,.34*k,.11,sun,True)
    p('Band',x,y-.5*k,z,2.03*k,.19*k,.13,sun)
    for i in range(3):
        p('Band',x+.05*k,y+(.04+.31*i)*k,z, (2.02+.14*i)*k,.14*k,.17,sun)
    for i in range(-2,3):
        p('Band',x+(.05+.51*i)*k,y+.32*k,z, .13*k, .82*k,.13,sun,(0,0,-i*5))
    p('Band',x-1.1*k,y+.24*k,z,.17*k,1.71*k,.21,sun,(0,0,15))
    p('Band',x-1.5*k,y+1.01*k,z,.57*k,.18*k,.19,sun)


def swag(s,x,y,z,width,count,drop,flags=False):
    def pt(j):
        u=j/count
        return (x+(u-.5)*width,y-drop*4*u*(1-u),z)
    for j in range(count):
        a,b=pt(j),pt(j+1)
        line(s,'Cord',a,b,.115 if flags else .069,edge)
        mid=((a[0]+b[0])/2,(a[1]+b[1])/2,z)
        if flags:
            triangle(s,a,b,(mid[0],mid[1]-width/count*1.08,z),[denim,cream,sun,red][j%4])
        else:
            s.part('Socket',mid[0],mid[1]-.14,z,.19,.3,.18,navy)
            s.part('Bulb',mid[0],mid[1]-.4,z,.46,.48,.46,light,kind=0,mat=288)


def tub(s,x,z,k=1,y=.2):
    for dy,h,w,c in [(.89,1.78,2.34,wood),(1.68,.43,2.64,oak),(1.92,.06,2.15,edge)]:
        s.part('Plank',x,y+dy*k,z,w*k,h*k,w*k,c)
    art(s,'plane',x,y+.92*k,z+1.21*k,1.46*k)
    for i in range(7):
        a=i*360/7
        r=.68*k
        s.ball(x+r*sin(rad(a)),y+(2.76+i%3*.18)*k,z+r*cos(rad(a)),.88*k,(2.54+i%3*.48)*k,.53*k,
               [jade,'829e23','317243'][i%3],angles=(27,a,0))
    s.ball(x,y+3.45*k,z,.88*k,3.82*k,.87*k,'91bf3e')


def awning(s,w,z,c,y=10.61,n=13):
    unit=w/n
    for j in range(n):
        shade=c if j%2==0 else cream
        x=(j-(n-1)*.5)*unit
        # A straight panel covers the upper half of each scallop.
        s.part('Awning',x,y+1.96,z+.11,unit+.012,.33,3.55,shade,(19,0,0))
        s.disc(x,y,z+1.69,unit-.035,.23,gold,True)
        s.disc(x,y+.049,z+1.78,unit-.11,.21,shade,True)
        s.part('Valance',x,y+.786,z+1.902,unit,1.54,.15,shade)
        s.part('Trim',x,y+1.51,z+1.991,unit,.106,.075,kraft)


def wing(s,x,y,z,direction):
    for j in range(3):
        length=4.9-j*1.03
        s.part('Ribbon',x+direction*length/2,y-j*.72,z,length,.76,.27,[sun,gold,'e78229'][j],(0,0,9*direction))


def stamp(s,key,x,y,z,size):
    s.part('Ticket',x,y,z,size,size,.12,cream)
    s.part('Ticket',x,y,z+.067,size*.9,size*.9,.065,denim)
    art(s,key,x,y,z+.15,size*.77)


def light_shade(s,x,z,y,drop):
    s.disc(x,y-drop*.5,z,.12,drop,ink)
    for j,(w,d,c) in enumerate([(.85,.4,gold),(1.8,.49,navy),(2.5,.27,slate),(2.18,.12,light)]):
        s.disc(x,y-drop-j*.31,z,w,d,c,mat=288 if j==3 else 272)
