"""Six inward-facing stands. Local coordinates use +Z as the public side."""
from math import sin,cos,radians as rad,atan2,degrees,hypot
from town import navy,red,blue,sky,cream,ivory,oak,wood,edge,sun,teal,jade,ink,label,pencil
from club_fixtures import (art,cart,title,plaque,triangle,swag,tub,awning,wing,stamp,offset,
                      line,gold,denim,milk,brick,light,kraft,slate,light_shade)


def side_sign(s,name,direction,w,d,c):
    # Signs over the open sides face arriving pilots and the return path.
    home,angle=s.origin,s.yaw
    s.origin=offset(s,direction*(w/2-.46),0,0)
    s.yaw+=90*direction
    p=s.part
    p('Header',0,13.35,0,d,1.13,1.07,c)
    s.origin=offset(s,-direction*(d/2-7.45),0,0)
    width=min(12.8,d-3)
    for k in (-1,1):
        p('Cord',k*width*.32,12.31,.63,.17,2.1,.17,gold)
    title(s,name.upper(),0,10.37,.41,width,3.68,c,offset_x=1.36)
    if name=='Shop':
        plaque(s,-width*.32,10.46,1.13,3,2.86,denim)
        cart(s,-width*.32,10.46,1.4,.87)
    else:art(s,{'Duels':'plane','Missions':'clipboard','Training':'star'}[name],-width*.32,10.46,1.21,2.81)
    s.origin,s.yaw=home,angle


def frame(s,name,w,d,c):
    f=d/2
    p=s.part
    p('Border',0,.064,0,w,.17,d,edge,solid=True)
    p('Mat',0,.17,0,w-.5,.065,d-.5,'f6d59f',solid=True)
    for side in [-1,1]:
        for j in [-1,1]:
            x=side*(w/2-.5)
            z=j*(f-.55)
            p('Pillar',x,7.1,z,.98,14,1.02,oak,solid=True)
            for h,sz,u,tint in [(1.3,2.3,1.3,c),(2.49,.3,1.4,gold),(11.72,.58,1.34,wood)]:
                p('Band',x,h,z,u,sz,u,tint)
        p('Brace',side*(w/2-1.8),10.89,f-.48,.54,4.3,.61,wood,(0,0,-45*side))
    p('Wall',0,6.7,-f+.2,w-.5,13,.5,c if name!='Duels' else denim,solid=True)
    p('Header',0,13.32,f-.6,w+1,2.18,1.52,c)
    if name!='Duels':p('Border',0,14.41,f+.07,w+1,.28,.53,kraft)
    p('Border',0,12.18,f+.08,w+1,.29,.31,gold)
    if name!='Duels':
        p('Roof',0,13.42,0,w+1,.62,d+1,c,solid=True)
        awning(s,w+.36,f+.21,c,n=13 if w>35 else 11)
    if name in ['Shop','Duels','Training','Missions']:
        side_sign(s,name,1 if name in ['Duels','Training'] else -1,w,d,c)


def shop(s):
    p=s.part
    title(s,'SHOP',0,15.06,12.36,19.85,5.07,denim,offset_x=2.5)
    plaque(s,-6.35,15.16,13.19,4.99,4.78,denim)
    cart(s,-6.35,15.16,13.49,1.37)
    for k in (-1,1):
        swag(s,k*9,10.24,12.91,17.6,7,1.21)
        tub(s,k*16.4,7,.94)
        x=10*k
        for h,w,t,c in [(1.25,9.25,2.1,navy),(.32,9.44,.31,gold),(2.32,9.55,.34,gold),(2.53,9.18,.145,cream),(2.61,8.34,.06,'ffd574')]:
            s.disc(x,h,4,w,t,c,solid=t>1,mat=272)
        s.disc(x,2.681,4,7.94,.054,'ffdf8a')
        s.disc(x,2.739,4,7.69,.04,'faefcc')
        for t in [-1,1]:
            p('Lamp',x+3.21*t,2.23,7.32,.54,.19,.32,'ffd364',mat=288)
        for j in range(5):
            a=(j-2)*28
            s.part('Bolt',x+4.64*sin(rad(a)),1.31,4+4.64*cos(rad(a)),.29,.29,.29,sun,kind=0)
        label(s,'Crane' if k<0 else 'Dragon',x,1.32,8.79,5.4,1.45,cream)
        for j in range(3):
            p('Shelf',k*10.8,3.08+2.99*j,-9.9,12, .35,2.3,oak)
            for h in range(4):
                a=k*10.8-4.27+h*2.84
                b=4.36+j*2.99
                col=[sun,denim,jade,red,sky][(h+j+(2 if k>0 else 0))%5]
                p('Stock',a,b,-9.98,2.55,2.19,1.84,col)
                p('Band',a,b+.85,-9,2.56,.22,.12,cream)
                art(s,['plane','star','paper','gift'][(h+j)%4],a,b-.1,-8.96,1.61)
    p('Counter',0,2.08,-4.54,16,3.7,3.15,navy,solid=True)
    p('Countertop',0,3.97,-4.54,16.8,.34,3.61,oak,solid=True)
    p('Band',0,.54,-2.92,16,.28,.2,gold)
    art(s,'plane',0,2.19,-2.81,3,2.6)
    for k in [-1,1]:
        for j in range(5):
            p('Ribbon',k*(2.5+j),2+.51*sin(j*1.51),-2.89,.67,.145,.13,cream,(0,0,21*k*cos(1.51*j)))
    # Register, ticket and coins
    p('Casing',-4,4.51,-4.52,3.1,.73,2,slate)
    p('Tool',-4,5.33,-4.72,2.64,1.35,1.02,navy,(-12,0,0))
    p('Ticket',-4,5.39,-4.14,2,.71,.08,'92ecbc',(-12,0,0))
    for j in range(5):s.disc(-6,4.21+.16*j,-4.3,1.05,.15,gold if j%2 else sun)
    p('Parcel',5,5,-4,2.5,1.77,1.73,wood)
    art(s,'plane',5,5,-3.09,1.54)
    # Toy clerk built from stock cylinders, balls and blocks.
    p('Counter',0,4.85,-6.62,2.54,3.34,1.42,blue)
    s.ball(0,7.42,-6.62,3.27,3.29,3.21,'fbd15a')
    for k in [-1,1]:
        s.ball(.55*k,7.56,-5.11,.27,.4,.18,ink)
        p('Sleeve',1.63*k,5.36,-6.35,.98,1.72,1.06,cream,(0,0,25*k))
        s.ball(1.97*k,4.76,-5.84,1.1,1.16,1.2,sun)
    for j in range(-2,3):
        p('Smile',j*.18,6.92+.042*j*j,-5.07-.036*abs(j),.23,.105,.135,ink,(0,0,j*20))
    s.ball(0,8.67,-6.62,3.56,1.91,3.53,blue)
    p('Cap',0,8.46,-5.08,3.25,.21,1.21,navy)
    art(s,'star',0,8.92,-4.89,.91)


def duels(s):
    p=s.part
    title(s,'DUELS',0,14.6,16.79,19.75,4.98,navy)
    for k in (-1,1):
        hue=red if k<0 else blue
        p('Band',k*10,.43,16.43,19.92,.29,.22,'cc3331' if k<0 else '1d6dd2',mat=288)
        p('Ribbon',k*19.49,4,16.59,1.31,.69,.19,hue,(0,0,k*23))
        p('Ribbon',k*19.49,5,16.59,1.31,.69,.19,sun,(0,0,k*23))
        swag(s,k*14,12.12,16.7,10.2,5,.91,True)
        plaque(s,k*13.14,14.37,16.36,8.4,4.88,navy)
        art(s,'plane',k*13.14,14.33,16.9,4.49,4.49,-12*k)
        art(s,'star',k*17.7,13.44,16.88,1.95)
        light_shade(s,k*17.82,14.36,12.29,.94)
        x=k*9.55
        label(s,'1v1',x,8.78,-15.78,7.14,2.82)
        for count,z,dep in [(1,-10.15,9),(2,5.5,17.5)]:
            p('Border',x,.3,z,18,.17,dep,navy,solid=True)
            for team in [-1,1]:
                xx=x+team*4.35
                shade=red if team<0 else blue
                p('Mat',xx,.42,z,8.58,.12,dep-.5,shade,solid=True)
                for h in range(count):
                    zz=z+(h-(count-1)*.5)*8.38
                    number=(0 if k<0 else 6)+(0 if team<0 else 3)+(1 if count==1 else h+2)
                    p('Ring'+str(number),xx,.504,zz,.04,7.65,7.65,ivory,(0,0,90),kind=2)
                    s.disc(xx,.544,zz,6.67,.04,shade)
            if count==2:
                p('Peg',x,2.2,z-dep/2,.34,4.4,.36,oak)
                label(s,'2v2',x,4.4,z-dep/2+.22,5,2.28)
        for t in [-1,1]:
            p('Flag',x+5.97*t,8.31,-16,3.63,1.65,.34,red if t<0 else blue)
        for i in range(9):
            for j in [-1,1]:
                p('Meter',x+j*8.63,.65,-13+i*3.26,.28,.22,2.36,'d62a24' if j<0 else '157abd',mat=288)
            p('Meter',x+(i-4)*1.94,.67,14.6,1.72,.22,.39,'c92d24' if i<4 else '196ccf',mat=288)
        # Paired windsocks and a finish stripe keep both courts distinct.
        for j in range(7):
            for row in range(2):
                p('Flag',x+(j-3)*1.15,11.29+row*.83,-15.7,1.14,.82,.13,cream if (j+row)%2 else navy)
    if s.name!='Volcano':
        art(s,'star',0,18,16.72,4.59)
        for k in [-1,1]:wing(s,k*1.59,18.52,16.51,k)
        return
    # Paper volcano above the marquee
    for k in [-1,1]:
        triangle(s,(0,20.22,16.16),(k*5,16.6,16.16),(0,16.6,16.16),wood,.39)
        line(s,'Ribbon',(0,20.15,16.52),(k*1.82,18.35,16.52),.49,red)
    for j in range(3):
        s.ball((j-1)*.65,20.7+j*.61,16,1.3+j*.45,1.06+j*.36,1.18,cream)

def hangar(s):
    p=s.part
    # Ribbed barrel roof over the bay. The cardboard end wall seals the arch.
    for i in range(16):
        def pt(t):return (16.36*cos(rad(t*11.25)),13.4+6.45*sin(rad(t*11.25)))
        (a,b),(x,y)=pt(i),pt(i+1)
        slope=degrees(atan2(y-b,x-a))
        width=hypot(x-a,y-b)
        for z,d,h,c in [(0,21.8,.44,teal if i%2 else '117676'),(10.96,.48,.53,gold),(-10.96,.48,.53,oak)]:
            p('Roof',(a+x)/2,(b+y)/2,z,width+.14,h,d,c,(0,0,slope))
        triangle(s,(a,b,10.59),(x,y,10.59),(0,13.23,10.59),teal if i%2 else '0e7971',.26)
    title(s,'HANGAR',0,14.55,11.23,19.5,4.64,'0b4b61')
    for k in [-1,1]:wing(s,k*1.69,19.14,11.17,k)
    art(s,'plane',0,18.79,11.73,6.42,5.54,-14)
    for k in [-1,1]:
        x=k*11.67
        p('Cabinet',x,2.45,-7.04,6.77,4.45,4.12,brick,solid=True)
        p('Countertop',x,4.78,-7.04,7.15,.43,4.29,oak)
        for j in range(4):
            p('Band',x,1+j*1.01,-4.9,6.32,.89,.19,red)
            p('Tool',x,1.05+j*1.01,-4.7,3.23,.2,.19,cream)
        p('Cork',x,8.85,-9.65,7.6,7.23,.39,kraft)
        for j in range(3):
            a=x+(j-1)*2.12
            p('Peg',a,11.17,-9.28,.23,.24,.47,edge)
            art(s,['wrench','ruler','pencil'][j],a,9.04,-9.12,4.57,1.88,90 if j!=0 else 45)
            s.disc(a,5.62,-6.8,1.46,1.26,[sun,jade,blue][j])
            s.disc(a,6.31,-6.8,1.52,.15,cream)
        tub(s,13.4,6,.92)
        light_shade(s,k*8,4,13.24,1.74)
    p('Paper',0,8,-9.63,15.15,8.36,.41,navy)
    for k in [-1,1]:
        p('Band',k*7.3,8,-9.37,.1,7.9,.06,sky)
        p('Band',0,8+k*3.88,-9.37,14.7,.1,.06,sky)
        for j in range(4):p('Dash',k*5.19,8.66-1.2*j,-9.33,2.65-j*.28,.11,.06,cream)
    art(s,'plane',0,8.35,-9.19,6.07,5.57,-30)
    for side in (-1,1):
        for h in [1.48,3.52]:
            p('Lamp',side*11.7,h,-4.66,.63,.29,.16,gold)
    for y,w,d,c in [(1.08,17.54,1.75,navy),(.38,17.79,.24,gold),(1.99,17.62,.21,gold),(2.11,16.89,.06,light),(2.2,15.45,.1,oak)]:
        s.disc(0,y,0,w,d,c,solid=d>1,mat=288 if c==light else 272)
    light_shade(s,0,4,13.24,1.26)


def chest(s,x,k,col,lid,opened=False):
    p=s.part
    def bit(name,y,z,w,h,d,c,angle=0,dx=0,solid=False):
        p(name,x+dx*k,.24+y*k,-.75+z*k,w*k,h*k,d*k,c,(angle,0,0),solid=solid)
    bit('Cabinet',2.24,0,7.56,4.45,5.68,col,solid=True)
    for y in [.25,4.4]:
        bit('Band',y,0,7.89,.34,5.91,gold)
    for sign in [-1,1]:
        bit('Band',2.26,0,.43,4.19,5.89,gold,dx=sign*3.37)
        for dy in [.85,3.75]:
            s.ball(x+sign*3.37*k,.24+dy*k,-.75+3*k,.21,.21,.21,cream)
    # Wrap the reinforcing brass straps over each curved lid.
    angle=25 if opened else 0
    def lidpoint(y,z):
        return (4.56+y*cos(rad(angle))+(z+2.84)*sin(rad(angle)),
                -2.84+(z+2.84)*cos(rad(angle))-y*sin(rad(angle)))
    y,z=lidpoint(0,0)
    bit('Curved lid',y,z,7.7,.37,5.92,gold,-angle)
    for j in range(10):
        a=rad((j+.5)*18)
        y,z=lidpoint(2.82*sin(a),2.82*cos(a))
        bit('Curved lid',y,z,7.56,.91,.23,lid,angle-j*18-9)
        for side in [-1,1]:
            y,z=lidpoint(2.95*sin(a),2.95*cos(a))
            bit('Band',y,z,.41,.97,.13,sun,angle-j*18-9,side*3.32)
        for side in [-1,1]:
            def pt(t):
                h,f=lidpoint(2.86*sin(rad(t)),2.86*cos(rad(t)))
                return (x+3.71*side*k,.24+h*k,-.75+f*k)
            triangle(s,pt(j*18),pt((j+1)*18),(x+3.71*side*k,.24+lidpoint(0,0)[0]*k,-.75+lidpoint(0,0)[1]*k),lid,.09)
    bit('Tool',3.98,3.05,1.74,1.47,.28,sun)
    s.disc(x,.24+4.18*k,-.75+3.23*k,.52*k,.16,ink,True)
    bit('Tool',3.83,3.24,.27,.49,.13,ink)
    stamp(s,'star' if opened else 'plane',x,.24+1.86*k,-.75+2.92*k,2.12*k)
    if opened:
        s.part('Prize',x,.24+k*4.62,-.75,6.59*k,.26,4.54*k,'ffbf52',mat=288)
        for j in [-1,0,1]:
            a=x+j*2.41*k
            p('Ticket',a,.24+5.09*k,.64,2.01*k,2.11*k,.16,cream,(0,0,-j*18))
            art(s,['plane','gift','star'][j+1],a,.24+5.21*k,.77,1.57*k,1.38*k,-j*18)


def rewards(s):
    title(s,'REWARDS',0,14.61,11.28,20.44,4.51,brick)
    plaque(s,0,16.91,10.85,16.29,6.64,brick)
    for j in [-1,0,1]:
        art(s,'star',j*4.76,18.39-abs(j)*.61,11.52,4.15-abs(j)*1.27)
        chest(s,j*10,1.18 if j==0 else 1,blue if j else gold,sky if j else red,j==0)
    for k in [-1,1]:
        swag(s,k*7.79,10.28,11.63,15.51,6,1.17)
        stamp(s,'ticket' if k<0 else 'star',k*8.3,9.51,-9.55,4)
        tub(s,k*13.34,6,.77)
    stamp(s,'plane',0,10.13,-9.55,4.66)


def training(s):
    p=s.part
    title(s,'TRAINING',0,14.61,11.31,21.8,4.71,denim)
    for j in [-1,0,1]:
        x=j*9.31
        p('Support',x,3.65,-6.41,.6,6.6,.58,edge)
        p('Plank',x,1.35,-6.41,4.61,.44,2,oak)
        for i in range(5):
            s.disc(x,7.5,-6+i*.16,6.64-1.36*i,.26,red if i%2==0 else cream,True)
        light_shade(s,x,-4,13.14,.36)
        p('Mat',x,3.06,4,8.9,.12,4.23,[red,sun,teal][j+1])
        # Raised launching trays tilt toward the visitor.
        p('Plank',x,3.6,3.97,8.47,.28,4.15,oak,(19,0,0))
        p('Mat',x,3.81,4,8.19,.14,4.04,[red,sun,teal][j+1],(19,0,0))
        p('Decal|plane',x,3.98,4.12,3.81,3.77,.05,cream,(-71,0,41),alpha=1)
        art(s,'star',x,1.81,6.27,2.14)
    p('Counter',0,1.61,4,29.5,2.74,4.33,navy,solid=True)
    p('Band',0,.59,6.21,29,.3,.15,gold)
    for j in [-1,1]:
        for n in range(5):
            p('Ribbon',j*(2.2+n*1.21),1.8+.38*sin(n*1.74),6.19,.78,.115,.08,cream,(0,0,24*j*cos(n*1.74)))
    p('Countertop',0,3.03,6.17,29.82,.26,.41,oak)
    for k in [-1,1]:
        plaque(s,k*12.8,14.36,10.9,4.78,4.64,denim)
        art(s,'star',k*12.8,14.42,11.22,3.38)
        swag(s,k*12.76,10.28,10.36,7.9,4,.69,True)
        tub(s,k*15.16,8.26,.74)


def missions(s):
    p=s.part
    title(s,'MISSIONS',0,14.63,11.33,20.55,4.92,teal)
    plaque(s,0,17.2,10.94,8.95,6.66,teal)
    art(s,'clipboard',0,18.6,11.49,4.84,4.58)
    art(s,'star',0,18.37,11.63,2.36)
    p('Cork',0,6.1,-5,28,11.4,1,wood,solid=True)
    for j in [-1,0,1]:
        x=j*8.8
        p('Cork',x,6.1,-4.45,8.46,10.5,.21,kraft)
        label(s,['Daily','Weekly','Goals'][j+1],x,9.08,-4.04,7.94,2.54,cream)
        for i in range(2):
            y=2.86+i*3.2
            p('Paper',x,y,-4.13,7.28,2.91,.15,ivory,(0,0,j*2-i*2))
            art(s,['clock','plane','paper','gift','wrench','star'][i+2*(j+1)],x-1.58,y,-3.93,2.74,2.49)
            art(s,'check',x+1.93,y,-3.93,1.57)
            s.ball(x-3.23,y+.98,-3.91,.38,.38,.4,red)
    for k in [-1,1]:
        x=k*15.76
        pencil(s,x,.2,9.86,10.16,.71)
        p('Plank',k*11.77,2.21,2.8,5.7,3.96,3.6,denim,solid=True)
        for i in range(3):
            p('Shelf',k*11.77,1.03+1.16*i,4.63,5.45,.96,.16,[red,sun,blue][i])
            p('Ticket',k*11.77,1.03+1.16*i,4.78,1.81,.43,.11,cream)
        p('Countertop',k*11.77,4.32,2.8,6,.3,3.86,oak)
        tub(s,k*11.77,2.91,.92,4.49)


def stand(s,name,w,d,c):
    frame(s,name,w,d,c)
    {'Shop':shop,'Hangar':hangar,'Duels':duels,'Training':training,
     'Missions':missions,'Rewards':rewards}[name](s)
