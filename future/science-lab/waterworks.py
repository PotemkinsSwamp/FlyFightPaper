"""Static waterworks exhibit in native parts. Local +Z faces the aisle."""

from math import pi, tau, cos, sin, atan2, hypot
from parts import I, V, yaw, basis
from north import pitch, roll

PAPER, CARD, FLUTE = 'EDB16B','C87E40','FFCD80'
OAK, HONEY, BUTTER, CREAM = '925128','CF813F','F5B970','FFE0A3'
WALNUT, TIMBER, BARK = '5F321F','84472B','4B291E'
RED, BRICK, DARKRED = 'C73A2C','B12C22','7A231E'
SHALE, SLATE, INK = '463D4C','564D5A','2A2532'
AZURE, BLUE, NAVY = '326EB2','205892','143B66'
TEAL, MINT, AQUA = '0A9594','48C9BB','5AE2F1'
BRASS, GOLD, IRON = 'B7681A','FFC345','B4AAB2'


def _tray(p):
    p.draw('Corrugation core',(0,2.45,0),(254,4.65,174),'7B4B26',solid=True)
    for v in (.4,4.6):
        p.draw('Kraft liner',(0,v,0),(260,.8,180),PAPER,solid=True)
    for s in (-1,1):
        for length,n in [(260,34),(180,24)]:
            def crest(i):
                x=length*(i/n-.5)
                y=.84 if i%2==0 else 4.16
                return (x,y,s*88.64) if n==34 else (128.64*s,y,x)
            for i in range(n):
                p.bar('Card flute',crest(i),crest(i+1),.67,FLUTE,depth=2.07)


def _window(p,pos,r=I,w=28,h=27):
    def plaque(label,x,y,d,u,v,t,c):
        p.draw(label,V(pos)+r@(x,y,d),(u,v,t),c,r)
    plaque('Window recess',0,0,.6,w,h,1.2,WALNUT)
    for s in (-1,1):
        plaque('Jamb',s*(w/2-1.58),0,1.54,3.15,h-5,3.3,CREAM)
        plaque('Sill',0,s*(h/2-1.55),2,w+1.4,3.1,4.1,BUTTER)
        for t in (-1,1):
            plaque('Warm pane',s*(w-7)/4,t*(h-7)/4,1.35,(w-8.6)/2,(h-8.6)/2,1.35,'FFCE43')
    plaque('Crossbar',0,0,2.26,w-6,1.73,1.75,HONEY)
    plaque('Mullion',0,0,2.28,1.72,h-6,1.76,HONEY)


def _mill(p):
    # The timber framing sits over a continuous red backing. The individual
    # overlapped courses stop short of one another to show thin shadow seams.
    cx,cz=-43,-10.5
    p.draw('Mill',(cx,54,cz),(151,98,90),DARKRED,solid=True)
    for s in (-1,1):
        for j in range(10):
            p.draw('Clapboard',(cx,11.52+9.6*j,cz+45*s),(151.4,9.36,1.24),[BRICK,RED,BRICK][j%3])
            p.draw('End siding',(cx+75.3*s,11.52+9.6*j,cz),(1.35,9.36,90),[RED,BRICK,BRICK][j%3])
        for y in (9,36,102):
            c=OAK if y==9 else BUTTER
            p.draw('Front beam',(cx,y,cz+45.6*s),(152,7,3.05),c)
            p.draw('End beam',(cx+75.6*s,y,cz),(3.05,7,91),c)
        for t in (-1,1):
            p.draw('Corner',(cx+74*s,55,cz+44.5*t),(6,99,5.7),CREAM)
        for dx in (-27,27):
            _window(p,(cx+s*76,67,cz+dx),yaw(s*pi/2),23,29)
            for t in (-1,1):
                p.bar('Cross brace',(cx+s*76,12,cz+dx+t*11),(cx+s*76,34,cz+dx-t*11),3.5,BUTTER)
        for dx in (-58,-20,18,56):
            for t in (-1,1):
                if s==1 and dx==-20: continue
                p.bar('Cross brace',(cx+dx+t*13,12,cz+47*s),(cx+dx-t*13,34,cz+47*s),3.6,BUTTER)
    _window(p,(-101,64,35.3),I,22,29)
    for u in (-95,-43,9):
        _window(p,(u,65,-56.2),yaw(pi))
    # Horizontal gable wedges. The tall (+Z local) end meets the centerline.
    for side in (-1,1):
        p.draw('Gable',(cx+38*side,146.5,cz),(91,87,76),BRICK,yaw(-side*pi/2),3,True)
        for s in (-1,1):
            f=cz+46.5*s
            p.bar('Rake',(cx+77*side,100,f),(cx,190,f),6,CREAM,depth=4.6)
            p.bar('King brace',(cx+18*side,105,f),(cx+44*side,139,f),5.7,BUTTER)
            p.bar('Truss',(cx,149,f),(cx+19*side,160,f),4.5,BUTTER)
            if side==1:
                p.draw('King post',(cx,168,f),(5.7,40,4.6),CREAM)
                p.draw('Tie',(cx,149,f),(68,4.5,4),BUTTER)
                _window(p,(cx,127,f-.38),yaw(0 if s==1 else pi),31,30)
                for j in range(1,9):
                    p.draw('Gable seam',(cx,103+9*j,f-1*s),((87-j*9)*1.67,.46,.48),DARKRED)
    # Separate dark slate courses with an exposed fluted cardboard roof edge.
    length=hypot(84.5,93)
    for s in (-1,1):
        mat=roll(-s*atan2(93,84.5))
        mid=V((cx+s*42.25,147.6,cz))
        p.draw('Roof core',mid,(length,4,112),'603C25',mat,solid=True)
        for y in (-2.19,2.19):
            p.draw('Kraft roof skin',mid+mat@(0,y,0),(length+1,.48,112.6),CARD,mat)
        for j in range(24):
            def point(i):
                return mid+mat@(length*(i/24-.5),(-1)**i*1.96,56.31)
            p.bar('Fluted edge',point(j),point(j+1),.61,FLUTE)
        for i in range(5):
            local=s*length*((i+.5)/5-.5)
            for j in range(8):
                color=[SHALE,'504654',SLATE,'4B444F'][(j+3*i)%4]
                p.draw('Shingle',mid+mat@(local,3.75,14*j-49),(length/5+.46,2.48,13.77),
                       color,mat@roll(-s*.057))
    p.draw('Ridge cap',(cx,196,cz),(7.1,3.85,113),SHALE)
    for y in range(5):
        for j in (-1,1):
            w=12.45 if y%2 else 25
            d=26 if y%2 else 12.95
            p.draw('Chimney brick',(-56+(6.28*j if y%2 else 0),176+y*7,-35+(0 if y%2 else 6.55*j)),
                   (w,6.9,d),[HONEY,PAPER][(y+(j+1)//2)%2],solid=True)
    p.draw('Chimney cap',(-56,211,-35),(28,6,29),PAPER,solid=True)
    p.draw('Chimney shadow',(-56,214.11,-35),(20,.3,21),BARK)


def _porch(p):
    x=-63
    p.draw('Door frame',(x,52,37),(40,63,5.1),CREAM)
    p.draw('Recess',(x,51.2,39.9),(30,57,.98),NAVY)
    for j in (-1,0,1):
        p.draw('Door plank',(x+j*9.74,51,40.7),(9.51,56,1),BLUE if j else AZURE)
    for v in (24,49,77):
        p.draw('Door rail',(x,v,41.28),(29.2,3.45,2.1),BLUE)
    _window(p,(x,63,41.52),I,20,19)
    p.bar('Handle rose',(x+9.9,49,41.8),(x+9.9,49,44),7.3,BRASS,round=True)
    p.ball('Handle',(x+9.9,49,44),2.9,GOLD,metal=True)
    for i in range(3):
        p.draw('Tread',(x,8.25+3.25*i,66.95-i*12.4),(39,6.5*(i+1),12.45),OAK,solid=True)
        p.draw('Bullnose',(x,11.75+i*6.5,66.95-i*12.4),(39.3,1.37,12.72),HONEY)
    for s in (-1,1):
        for j in (0,3):
            p.draw('Newel',(x+s*19,16.67+4.9*j,70-j*9.32),(4.68,22.6,4.68),CREAM)
        p.bar('Rail',(x+s*19,28,72),(x+s*19,43.9,41),4.78,CREAM)
        p.bar('Canopy support',(x+s*19,69,38),(x+s*19,81,52),4.71,BUTTER)
    r=pitch(.343)
    p.draw('Canopy',(x,86,46.5),(54,3.5,23),HONEY,r,solid=True)
    for i in range(5):
        for j in (-1,1):
            p.draw('Awning tile',V((x,86,46.5))+r@((i-2)*10.8,2.66,5.72*j),(10.6,2.15,11.57),SLATE if i%2 else SHALE,r)
    p.draw('Awning edge',(x,82,57.7),(54,1.31,.81),BUTTER)


def _wheel(p):
    x,y,z=32,65,58
    # A shallow, stopped stream beneath the buckets. The race is the
    # grounding surface, the water stays non-colliding.
    p.draw('Channel',(x,6.42,z),(116,2.84,40),OAK,solid=True)
    p.draw('Pool',(x,9,z),(113,3.2,39.9),'087C89')
    p.draw('Water skin',(x,10.9,z),(112,1.36,39.68),AQUA,fade=.43)
    for s in (-1,1):
        p.draw('Race board',(x+s*56.42,12,z),(3.28,14,40),HONEY,solid=True)
        p.draw('Stand',(x+s*41,19,z+17),(6.83,24,6.64),OAK)
        p.draw('Bearing post',(x+s*42,19,z-17),(7.8,24,7.4),TIMBER)
    for i in range(15):
        a,b=x-48+(i*29)%96,42+(i*17)%31
        p.bar('Ripple',(a-2.8,11.63,b),(a+2,11.61,b+1.37),.37,'BFF2EC')
        p.bar('Ripple',(a+2,11.61,b+1.37),(a+4.92,11.63,b-.32),.46,MINT)
    for i in range(12):
        a=tau*i/12+.132
        r=roll(a)
        p.draw('Turquoise bucket',V((x,y,z))+r@(47,0,0),(11,4.71,28),TEAL,r,solid=True)
        p.draw('Bucket lip',V((x,y,z))+r@(52.2,1.49,0),(1.68,5.59,28.78),MINT,r)
    for s in (-1,1):
        center=V((x,y,z+13.9*s))
        for j in range(4):
            p.draw('Oak spoke',center,(96,7.3,4.69),HONEY if s==1 else OAK,roll(j*pi/4),solid=True)
        for j in range(24):
            field=roll((j+.5)*tau/24)
            p.draw('Wheel rim',center+field@(47.55,0,0),(10.32,13.73,5.14),
                   [HONEY,'D58A45','D48234'][j%3] if s==1 else OAK,field,solid=True)
        for j in range(8):
            field=roll(j*pi/4)
            p.draw('Spoke block',center+field@(47.4,0,s*2.8),(11.2,11.36,3.8),BUTTER,field)
            if s==1:
                p.ball('Peg',center+field@(47.4,0,4.6),1.24,HONEY)
    p.bar('Axle',(x,y,22),(x,y,78),14,WALNUT,round=True,solid=True)
    p.bar('Boss',(x,y,73),(x,y,78.4),22,BRASS,round=True,metal=True)
    for j in range(8):
        p.ball('Hub bolt',(x+8.65*cos(j*pi/4),y+8.65*sin(j*pi/4),78.26),1.24,GOLD,metal=True)
    p.ball('Axle button',(x,y,78.63),4.75,GOLD,metal=True)


def waterworks(p):
    _tray(p)
    _mill(p)
    _porch(p)
    _wheel(p)
    x,z=81,-26
    for s in (-1,1):
        for t in (-1,1):
            p.draw('Pier',(x+s*29,71,z+t*29),(9,132,9),TIMBER,solid=True)
            p.draw('Foot',(x+s*29,12,z+t*29),(12,14,12),OAK)
            for y in (17,74):
                for k in (-1,1):
                    p.bar('Diagonal',(x+k*29,y,z+s*29),(x-k*29,y+55,z+s*29),6,OAK)
                    p.bar('Diagonal',(x+s*29,y,z+k*29),(x+s*29,y+55,z-k*29),6,OAK)
        for y in (74,132):
            p.draw('Rail',(x, y,z+29*s),(68,8,9),WALNUT,solid=True)
            p.draw('Rail',(x+29*s,y,z),(9,8,68),WALNUT,solid=True)
    p.draw('Deck',(x,135,z),(69,4,68),TIMBER,solid=True)
    p.disc('Cistern',x,137,z,33,83,NAVY,solid=True)
    for j in range(24):
        r=yaw(tau*j/24)
        p.draw('Blue stave',V((x,178.5,z))+r@(0,0,33),(8.62,83,2),
               [BLUE,AZURE,'2367A4'][j%3],r)
    for y in (146,176,206):
        p.disc('Steel hoop',x,y,z,35.2,8,IRON,metal=True)
        for j in range(16):
            p.ball('Rivet',V((x,y+4,z))+yaw(j*tau/16)@(0,0,35),1.6,'E8D9C7',metal=True)
    p.disc('Eaves',x,219,z,40,2.6,DARKRED,solid=True)
    p.taper('Tank roof',x,221,z,40,2,39,RED,segments=16,solid=True)
    for j in range(16):
        r=yaw(j*tau/16)
        p.bar('Fold',V((x,221,z))+r@(0,0,40),(x,262,z),1.4,DARKRED)
    p.disc('Finial socket',x,256,z,6,5,BRASS)
    p.ball('Finial',(x,264,z),5,GOLD,metal=True)
    # Balcony supported by the outside pair of uprights. Keep its edge on the tray.
    p.draw('Walkway',(110,134,z),(37,5,67),HONEY,solid=True)
    for s in (-1,1):
        for zz in (z+s*31,z+s*11):
            p.draw('Picket',(126,147,zz),(3,23,4),OAK)
        p.draw('Corner',(106,147,z+31*s),(4,23,4),OAK)
        p.draw('Handrail',(116,158,z+31*s),(24,4,5),HONEY)
        p.bar('Strut',(111,113,z+s*29),(126,132,z+s*29),5,TIMBER)
        p.draw('Ladder rail',(123,69,z+s*8),(4,128,3),HONEY,solid=True)
        p.draw('Guard',(126,158,z+s*21),(4,4,22),HONEY)
    for i in range(11):p.draw('Step',(123,14+11*i,z),(3,3,16),BUTTER)
    # Copper outlet bends onto the sluice above the near side of the wheel.
    u=V((66,167,3))
    v=V((44,167,20))
    pipe=[u,v,V((39,165,24)),V((36,159,26)),V((36,145,26))]
    for a,b in zip(pipe,pipe[1:]):
        p.bar('Copper',a,b,11,'CB6928',round=True,metal=True)
        p.ball('Elbow',a,5.5,'CB6928')
    for a,b in [(u,v),(pipe[-1],pipe[-2])]:
        p.bar('Ferrule',a+(b-a)*.24,a+(b-a)*.42,14,GOLD,round=True,metal=True)
    for s in (-1,1):
        p.bar('Channel wall',(36+10*s,142,15),(36+10*s,122,65),10,HONEY,depth=3,solid=True)
        p.bar('Support',(36+s*9,104,27),(36+s*9,130,27),5,OAK)
    for name,y,w,d,c in [('Bed',136,23,3,OAK),('Flow',139,17,3,AQUA)]:
        p.draw(name,(36,y-10,40),(w,d,hypot(20,50)),c,pitch(atan2(20,50)))
    for j in range(6):
        p.bar('Cascade',(29+2.8*j,119,64),(29+2.8*j,114-j%3,68),2.94,MINT if j%2 else AQUA,fade=.14)
