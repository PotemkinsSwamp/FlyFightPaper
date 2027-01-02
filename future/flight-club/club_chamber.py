"""The two observation decks and the shared room around the six stands."""
from math import cos,sin,radians as rad,hypot,atan2,degrees
from town import jade,navy,red,blue,teal,cream,ivory,wood,oak,sun,grey,edge,sky,ink
from club_fixtures import brick,offset,art,triangle,plaque,title,swag,tub,denim,light,kraft,gold
from club_stands import stand


def compass(s,z,r,stars=False):
    for index,(scale,c) in enumerate([(1,edge),(.98,gold),(.93,cream),(.9,denim)]):
        s.disc(0,index*.029,z,2*r*scale,.028,c)
    def at(a,q,y):
        return (r*q*sin(rad(a)),y,z+r*q*cos(rad(a)))
    for j in range(32):
        x,y,t=at(j*11.25,.848,.103)
        s.part('Tick',x,y,t,.19,.047,r*(.08 if j%4==0 else .033),cream,(0,j*11.25,0))
    if stars:
        for j in range(8):
            x,y,t=at(j*45,.65,.146)
            art(s,'star',x,y,t,r*.19,None,0,True)
    else:
        for j in range(8):
            a=45*j
            for k in [-1,1]:
                y=.151+.007*j
                triangle(s,at(a,0,y),at(a,.838 if j%2==0 else .61,y),at(a+k*22.5,.31,y),sun if k<0 else 'ed961b',.037)
    art(s,'plane',0,.284,z,r*.98,r*.93,-13,True)


def bench(s,x,z,deck=False):
    p=s.part
    for i in [-1,1]:
        p('Support',x+i*3.42,.82,z,.53,1.64,2.49,navy,solid=True)
        p('Post',x+i*3.42,2,z-1,.44,3.9,.45,navy,solid=True)
        p('Band',x+i*3.42,.24,z,.81,.24,2.69,gold)
        p('Sit',x+2.25*i,1.78,z,3.9,.14,1.95,navy,(0,180,0),solid=True,alpha=1)
    if deck:
        for y,b in [(1.32,-.47),(1.32,.46),(2.58,-1.16),(3.54,-1.16)]:
            for dx,l,c in [(0,9,sun),(4.7,.4,grey),(5.34,.88,'f16056'),(-4.86,.78,kraft),(-5.45,.44,ink)]:
                diameter=.88 if dx>-4 else (.62 if dx>-5 else .3)
                p('Pencil seat',x+dx,y,z+b,l,diameter,diameter,c,kind=2)
    else:
        for i in range(3):p('Plank',x,1.64,z-.75+i*.75,9,.25,.69,oak,solid=True)
        for y in [2.62,3.5]:
            p('Plank',x,y,z-1.16,9,.79,.31,wood,solid=True)
            for side in [-1,1]:s.disc(x+3.4*side,y,z-.986,.19,.08,gold,True)


def gate(s):
    p=s.part
    # Clear span. The first step of the tour has an uninterrupted view through it.
    for k in [-1,1]:
        p('Post',k*17.77,13,-69,1.61,26,1.49,wood,solid=True)
        for i in range(3):
            p('Band',k*17.77,1.4+i*2,-69,1.93,2,1.95,[navy,red,sun][i])
        for j in range(10):
            a=rad(4.5+9*j)
            p('Arch',17.77*k*cos(a),26+17.77*sin(a),-69,1.65,3.03,1.59,oak,(0,0,k*(4.5+9*j)))
            p('Band',17.1*k*cos(a),26+17.1*sin(a),-68.14,.49,2.78,.15,gold,(0,0,k*(4.5+9*j)))
    title(s,'FLIGHT CLUB',0,39,-67.68,48.5,8.54,red)
    for k in [-1,1]:
        p("Arch",k*10.8,43.83,-67.76,22.04,1.26,.38,wood,(0,0,-k*10))
        art(s,'star',k*10.68,47.26,-67,5.5)
        art(s,'pencil',k*18,46.48,-67,10,2.99,16*k if k<0 else 196)
    art(s,'plane',0,48.47,-66.86,13.45,10.09,-23)


def deck(s,rear):
    p=s.part
    p('Walk',0,-.45,-93,37.5,.84,43,'e8bd77',solid=True)
    p('Deck edge',0,-2,-102,65,3.76,30,edge,solid=True)
    p('Walk',0,-.074,-102,64,.112,29,'e8bd77',solid=True)
    compass(s,-98,8.9,rear)
    for k in (-1,1):
        p('Edge',k*18.9,2,-81,.5,5,14,oak,solid=True)
        for x,z,w,d in [(32*k,-102,.5,30),(k*25,-87.6,14,.5),(k*16,-116,32,.5)]:
            for h in [3.22,1.54]:
                p('Rail',x,h,z,w,.64,d,navy)
            p('Walk limit',x,5,z,w,10,d,navy,solid=True,alpha=1)
            for t in range(5):
                xx,zz=x+(t-2)*w*.25,z+(t-2)*d*.25
                p('Post',xx,1.8,zz,.71,3.68,.71,oak)
                p('Band',xx,3.54,zz,.88,.43,.88,sun)
        home,yaw=s.origin,s.yaw
        s.origin=offset(s,k*21,0,-95)
        s.yaw+=-k*128
        bench(s,0,0,True)
        s.yaw,s.origin=yaw,home
        tub(s,k*28,-112,1.68)
    if rear:
        p('Frame',-9,2.57,-115.31,10.43,5.21,.32,gold)
        p('Paper',-9,2.57,-115,10,4.84,.29,navy)
        from club_fixtures import line
        for i in range(5):
            def pos(n):return (-13+n*2,2.48+.85*sin(n*1.95),-114.77)
            if i:line(s,'Tick',pos(i-1),pos(i),.085,cream)
            art(s,'star',-13+i*2,2.48+.85*sin(i*1.95),-114.69,1.22)
    for i in range(3):
        a=i*120
        p('Tripod',8+1.04*sin(rad(a)),2.18,-111+1.04*cos(rad(a)),.32,4.65,.38,wood,(-24,a,0))
    for pos,length,w,c in [(0,5.1,1.37,blue),(-2.32,.76,1.93,gold),(-2.78,.36,1.59,navy),(1.8,.45,1.56,gold),(3.02,1.05,.89,navy),(3.56,.3,1.05,gold)]:
        p('Scope',8,5.31-pos*.26,-111+pos,length,w,w,c,(0,90,14.6),kind=2)
    s.disc(8,4.47,-111,1.43,1.17,gold)
    gate(s)


def walls(s):
    p=s.part
    # Paper bands tuck inside the existing cone. Keep both portals clear.
    for j in range(64):
        a=j*360/64
        t=rad(a)
        if abs(sin(t))>.245:
            p('Walk limit',77*sin(t),6,77*cos(t),8,12,.6,navy,(0,a,0),alpha=1,solid=True)
        if j%2 or abs(sin(t))<.27:continue
        p('Rib',68.8*sin(t),28,68.8*cos(t),1.13,59,1.35,oak,(-17,a,0),mat=512)
        s.ball(63*sin(t),26,63*cos(t),1.45,1.45,1.45,'ffe197',mat=288)
    for j in range(12):
        a=15+j*30
        t=rad(a)
        s.origin=(57.4*sin(t),0,57.4*cos(t))
        s.yaw=a+180
        # Stop the garlands at the portal frame so they never cross the wordmark.
        if j not in (0,5,6,11):
            swag(s,0,42.7,0,30.93,10,5.4,True)
            for side in (-1,1):p('Brace',side*15.42,42.7,-1,.39,.44,2.7,wood)
        if j in (1,4,7,10):
            # Offset widths and warm tones give each folded stream a bright center.
            for i,(x,dx) in enumerate([(2,-3),(-1,4),(3,-5),(-2,2),(0,-3),(-3,5)]):
                y=15+i*9
                for k,(ww,c) in enumerate([(9.04,'b42718'),(6.3,'f86418'),(2.76,'ffbe30')]):
                    p('Paper',x+dx/2+k*.4,y,(y-42)*.32-4+k*.72,ww,hypot(9.53,dx)+2.74,.7,c,
                      (17.75,0,-degrees(atan2(dx,9.53))),mat=272)
        elif j in (0,5,6,11):
            x=(-1 if j in (0,6) else 1)*7.66
            p('Frame',x,28,-6.34,8.97,9.21,.48,wood,(0,0,5))
            p('Brace',x,28,-8.49,.61,6.6,4.3,wood)
            p('Paper',x,28,-6,8.62,8.95,.25,cream,(0,0,5))
            art(s,'drawing1' if j in (0,11) else 'drawing2',x,28,-5.65,8.4,8.2,5)
    s.origin=(0,0,0)
    s.yaw=0

def avenue(s,desk):
    from town import pencil,pot
    # The street stays on its original surface. The neutral desk gets a cutting
    # mat, scale marks and a double dash pointing out towards both landing rings.
    p=s.part
    far=69 if desk else 91
    bound=72 if desk else 73
    p('Walk',0,-.36,0,2*bound,.68,far*2,'468581',solid=True,alpha=0 if desk else 1)
    for side in [-1,1]:
        for x,z,w,d in [(side*bound,0,.36,2*far),(0,side*far,2*bound,.36)]:
            p('Walk limit',x,6,z,w,13,d,navy,solid=True,alpha=1)
        if desk:
            for i in range(1,15):
                p('Tick',i*side*5,.003,0,.058,.02,137,'7aa69a')
            for i in range(1,14):
                p('Tick',0,.011,i*side*5,143,.018,.064,'7aa69a')
            p('Lane',side*6,.045,0,.37,.05,137,cream)
            for i in range(7):
                p('Dash',0,.039,(23+6*i)*side,.57,.05,2.98,sun)
            for j in [-1,1]:
                p('Rail',side*71,2.25,j*34,.42,.64,68,navy)
                for k in range(6):p('Post',side*71,1.51,j*(k*12+5),.75,3.02,.75,oak)
                p('Rail',0,2.3,j*68,142,.55,.54,navy)
                for k in range(5):p('Post',k*16*side,1.6,j*68,.71,3.2,.71,oak)
        else:
            for j in [-1,1]:
                p('Tower pier',side*68,11,j*68,25,23,25,edge,solid=True,alpha=1)
                if j==1:p('Station apron',side*55,.011,-3,27,.046,33,'edca92')
                p('Station apron',side*33,.01,j*42,41,.043,34,'edca92',(0,-side*j*38,0))
        # The skyline is framed by a pencil gateway on the desk, a tram stop
        # style double arch and two shaded park benches under the tower.
        if desk:
            pencil(s,side*16,.05,-50,21.4,1.06)
            bench(s,side*12,-60,True)
        else:
            p('Pillar',side*17,10,-53,2.4,20,2.4,brick,solid=True)
            for j in range(5):
                p('Band',side*17,1.78+3.7*j,-53,2.95,.59,2.95,[gold,blue,cream,navy,oak][j])
            p('Brace',side*14,16,-53,1.26,10,1.43,oak,(0,0,-side*46))
            bench(s,side*12,-80)
            for j in [-1,1]:
                x=side*20
                z=j*73
                p('Post',x,6,z,.64,12,.64,navy,solid=True)
                p('Plinth',x,1.25,z,1.88,2.5,1.88,teal,solid=True)
                p('Lamp',x,12,z,2.52,2.9,2.52,'ffe6a6',mat=288)
                p('Cap',x,13.53,z,3.29,.57,3.29,navy)
                s.ball(x,14.13,z,.98,.99,.98,gold)
                pot(s,side*16,z,1.63)
        swag(s,side*32,23.4,-50 if desk else -53,32,10,5.8,True)
    z=-50 if desk else -53
    p('Header',0,20,z,37,2.3,2.31,navy)
    title(s,'FLIGHT CLUB',0,20,z+1.45,36,6.31,blue if desk else red)
    for k in [-1,1]:art(s,'star',k*8,26,z+1.61,4)
    art(s,'plane',0,26,z+1.78,10,8,-20)
    if not desk:
        # Clock medallion over a second station facing arrivals from the street.
        s.disc(0,25,z,10,.81,navy,True)
        s.disc(0,25,z+.5,9,.66,gold,True)
        for k in [-1,1]:
            p('Cord',k*48,17,z,.41,17,.44,oak)
            p('Cap',k*48,25,z,.88,1.2,.87,gold)
    else:
        for k in [-1,1]:p('Post',k*48,11.72,z,.45,23.44,.49,navy)
    compass(s,0,19)


def plaza(s):
    # Pilot units. Local +Z is each building's entrance. The two decks straddle
    # the actual tunnel, whose center is at world X=0. No changes to the map.
    p=s.part
    s.module('Chamber')
    volcano=s.name=='Volcano'
    if volcano:
        s.disc(0,-.44,0,157,.84,'bf945c',solid=True)
        compass(s,0,20)
        walls(s)
    else:
        avenue(s,s.name=='Desk')
    def turn(name,x,z,a):
        s.module(name)
        s.origin=(x,0,z)
        s.yaw=a
    def reset():
        s.yaw=0
    for side in ([-1,1] if volcano else []):
        turn('North deck' if side==-1 else 'South deck',0,0,0 if side==-1 else 180)
        deck(s,side>0)
        reset()
    # Six independent shopfronts. All face the origin.
    for name,x,z,a,w,d,c in [
        ('Shop',-33,41,142,38,23,red),('Duels',33,41,-142,40,33,blue),
        ('Hangar',-56,-3,90,32,21,teal),('Rewards',56,-3,-90,32,21,'b84935'),
        ('Training',-33,-45,38,34,21,blue),('Missions',33,-45,-38,34,21,jade)]:
        turn(name,x,z,a)
        stand(s,name,w,d,c)
        reset()
    for k in [-1,1]:
        for j in [-1,1]:
            turn('Seating',k*20,j*12,-120*k if j>0 else -60*k)
            bench(s,0,0)
            reset()
    turn('Pilot station',-11,60,0)
    p('Seat',0,1.7,0,3.1,.54,3,blue,solid=True)
    p('Console',0,2.47,-2.2,5.7,.38,1.7,oak,solid=True)
    p('Chair support',0,.85,0,.7,1.7,.7,navy)
    for j in range(-1,2):
        p('Casing',j*1.72,3.15,-2.23,1.66,1.31,.21,navy,(-16,0,0))
        p('Ticket',j*1.72,3.18,-2.08,1.44,.94,.13,sky,(-16,0,0))
    for k in [-1,1]:
        p('Post',k*2.41,1.24,-2.2,.41,2.45,1.49,wood)
    s.save()
