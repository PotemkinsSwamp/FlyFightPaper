"""Classroom display cases, hanging science mobiles and tabletop experiments."""
from math import pi, tau, cos, sin
from parts import V, yaw, item, prop, ET
from north import pitch, roll
from classroom import print_face, oval, mount, DYES, CREAM, BLUE, TEAL, GOLD, DARK, RED, EDGE, MAPLE, STEEL
from layout import TABLE, CEILING
import numpy as np

MINT, WHITE, HONEY, PURPLE = '80DFB2','FFF9E5','F19730','8039A9'


def label(p,name,pt,width,height,text,back,ink,marker=False):
    board=p.m.part(name,p.origin+p.axes@V(pt),(width,height,1.5),back,p.axes,solid=False)
    gui=item(board,'SurfaceGui','Printing')
    g=gui.find('Properties')
    prop(g,'token','Face',2)
    prop(g,'token','SizingMode',1)
    prop(g,'float','PixelsPerStud',min(4,110/height))
    prop(g,'float','LightInfluence',.12)
    field=item(gui,'TextLabel','Type').find('Properties')
    prop(field,'string','Text',text)
    prop(field,'token','Font',38 if marker else 4)  # PermanentMarker / SourceSansBold
    prop(field,'bool','TextScaled','true')
    prop(field,'float','BackgroundTransparency',1)
    prop(field,'Color3uint8','TextColor3',0xff000000+int(ink,16))
    # Roblox caps scaled type at 100 px. Keep the canvas near that cap.
    inset=.179 if name=='Title' else .107 if marker else .06
    pad=.04 if marker else .12
    for key,w,h in [('Position',inset,pad),('Size',1-2*inset,1-2*pad)]:
        node=ET.SubElement(field,'UDim2',name=key)
        for k,v in zip(('XS','XO','YS','YO'),(w,0,h,0)):
            ET.SubElement(node,k).text=str(v)


def room_sign(m):
    # Face over the donor's baked lettering. The new sign remains editable.
    p=mount(m,'Room sign',-1600,584,875,pi/2)
    p.draw('Frame',(0,0,31),(176,39,26),DARK)
    label(p,'Number plate',(0,0,44.5),169,34,'Room 14',CREAM,DARK)
    for s in (-1,1):p.ball('Screw',(s*78,0,45.2),2.4,'C69248')


def walls(m):
    # A ribbon of atomic symbols follows the window header, with warm and
    # cool paper cards separating chemical families. Keep the glazing clear.
    p=mount(m,'Elements',0,844,-1300,0)
    symbols='H He Li Be B C N O F Ne Na Mg Al Si P S Cl Ar'.split()
    for i,s in enumerate(symbols):
        x=(i-8.5)*161
        col=(TEAL,PURPLE,RED,BLUE,GOLD,TEAL,TEAL,TEAL,'84AD37',PURPLE,RED,BLUE,
             'CE6939',GOLD,TEAL,TEAL,'84AD37',PURPLE)[i]
        p.draw('Paper backing',(x,0,2),(139,136,4),col,roll(.012*sin(2.2*i)))
        p.draw('Index card',(x,0,5.1),(130,128,2.15),CREAM)
        label(p,'Paper art '+str(i),(x,0,6.98),129,127,s,CREAM,DARK)
        p.ball('Red tack',(x,54,10),5.15,'D7241F')
        p.ball('Reflection',(x-1.5,55.5,14.5),1.3,'FFB374')
    # Physical pin-and-thread diagrams stand away from felt backing.
    for i,(x,z,a,title,points) in enumerate([
        (-1599,-1142,pi/2,'Cassiopeia',[(-92,51),(-49,-19),(-6,16),(44,-41),(91,35)]),
        (-1599,1179,pi/2,'The Dipper',[(-86,55),(-57,51),(-27,27),(-8,-14),(12,-73),(74,-60),(84,2),(-8,-14)]),
        (1599,1122,-pi/2,'Orion',[(-55,67),(52,88),(13,8),(0,0),(-14,-8),(-62,-85),(60,-68),(13,8)]),
        (1599,-1122,-pi/2,'Leo',[(-91,-51),(-48,11),(9,5),(8,51),(40,88),(78,65),(48,46),(56,-42),(-91,-51)])]):
        p=mount(m,'Star board '+str(i),x,526,z,a)
        width=208 if i==1 else 234
        p.draw('Oak frame',(0,0,5),(width,339,10),EDGE)
        p.draw('Felt',(0,0,12),(width-16,322,5),'1D325A')
        p.draw('Mounting tape',(0,128,15.1),(width-29,48,1.3),'D2933F',roll(-.017))
        label(p,'Name',(0,128,16.55),width-34,44,title,CREAM,DARK,marker=True)
        for side in (-1,1):
            p.draw('Maple lip',(side*(width/2-5),0,12),(10,337,7),MAPLE)
            p.draw('Maple rail',(0,side*164,12),(width-20,10,7),MAPLE)
            p.ball('Label pin',(side*(width/2-26),134,18.6),4.9,GOLD)
            p.ball('Glint',(side*(width/2-26)-1,136,22.4),1.5,WHITE)
            p.ball('Felt pin',(side*(width/2-24),-147,18),4,GOLD)
        for j,(u,v) in enumerate(points):
            if j:p.bar('Thread',(*points[j-1],19),(u,v,19),3.4,'84D1F9',round=True)
            p.ball('Brass pin',(u,v,19),6.3,GOLD)
            p.ball('Highlight',(u,v,24),3.1,WHITE)
        for j in range(18):
            p.ball('Star',((j*79)%176-88,(j*51)%235-136,15),1.1+j%3,'BED9FF')
    # Relief cases above the two banks of glass cabinets.
    for side in (-1,1):
        p=mount(m,'Collection '+str(side),side*900,536,1300,pi)
        p.draw('Box',(0,0,7),(513,233,14),EDGE)
        p.draw('Lining',(0,0,15),(504,224,4),'172B46')
        label(p,'Header',(0,84,17.75),462,37,'Mineral collection' if side==1 else 'Pollinator collection',CREAM,DARK,marker=True)
        for end in (-1,1):
            p.draw('Upright',(end*252,0,25),(12,236,50),MAPLE)
            p.draw('Sill',(0,end*112,25),(492,12,50),MAPLE)
            p.ball('Brass fastener',(end*222,85,20),5.1,GOLD)
        for j in range(5):
            x=(j-2)*97
            p.draw('Card',(x,-21,18.75),(92,154,3.5),'FFF2CA')
            if side==1:
                mineral(p,j,x)
            else:
                butterfly(p,j,x)
    p=mount(m,'Spectrum',-1600,840,0,pi/2)
    # A cut-paper title, centered on the clock. Tabs tuck under the face.
    p.draw('Ribbon mat',(0,-2,9),(442,98,6),'12203C')
    p.draw('Gold leaf',(0,0,12.9),(440,94,1.8),'EEAC32')
    label(p,'Title',(0,0,14.55),432,86,'FLIGHT LAB','18355D',WHITE,marker=True)
    for sign in (-1,1):
        p.draw('Fold',(sign*222,0,7),(26,78,5),'0F2540')
        p.draw('Foil stripe',(0,sign*39,15.6),(401,1.6,1),GOLD)
        for i in range(5):
            rot=roll(i*tau/5)
            for side in (-1,1):
                axes=np.column_stack((-side*rot[:,2],side*rot[:,0],-rot[:,1]))
                p.draw('Folded star',V((sign*179,0,17))+rot@(side*3,13,0),
                       (2,6,18),GOLD if side==1 else 'FFE389',axes,3)
        p.draw('Foil center',(sign*179,0,17),(2.5,18,18),GOLD,yaw(pi/2),2)
    for s in (-1,1):
        for j,c in enumerate([RED,HONEY,GOLD,'7BAF37',TEAL,BLUE,PURPLE]):
            p.draw('Paper strip',(s*(290+155*j),0,3.3),(155,76,6),c)
        p.ball('Tack',(s*1280,0,8),5.5,GOLD)
        for k in range(40):
            x=230+k*26
            if abs(x-1018)<58:continue
            p.draw('Flight path',(s*x,14*sin(x/72),7),(16,4,.9),WHITE,roll(s*.19*cos(x/72)))
        print_face(p,23,(s*1018,10,12),112,91,roll(-.35 if s<0 else pi-.35))


def butterfly(p,j,x):
    # Paper specimens are authored into the place itself. Their centers
    # touch the backing at 20.5. Only the outer wing tips lift off the card.
    ink,color,accent,angle,fore,hind=[
        ('372236','FF7B1D','FFCB42',.70,55,39),
        ('392635','FFD727','FF9E2B',.59,57,36),
        ('162447','198AE4','50E4FB',.79,53,43),
        ('9D7041','FFFADE','EFCF8B',.67,48,37),
        ('3C1833','C74128','FF9133',.83,51,42)][j]
    center=V((x,-18,21.4))
    for side in (-1,1):
        fold=yaw(-side*.105)
        for top,length in [(True,fore),(False,hind)]:
            r=fold@roll(-side*(angle if top else pi-.64))
            def on(u,v,z=0):return center+r@(side*u,v*length,z)
            width=length*((.45,.51,.55,.56,.47)[j] if top else .62)
            back=0 if top else .65
            oval(p,'Upper wing' if top else 'Lower wing',on(0,.48,back),
                 (width,length,1.8),ink,r)
            oval(p,'Colored panel',on(0,.46,back+.61),(width-4.2,length-6,1.5),color,r)
            for u in (-1,1):
                p.bar('Wing vein',on(0,.13,back+1.2),on(width*.30*u,.76,back+1.2),
                      .85,ink,round=True)
            oval(p,'Wing light',on(0,.44,back+1.21),(width*.22,length*.47,.64),accent,r)
            if j in (1,3,4) or (j==2 and not top):
                radius=6.6 if j==4 and top else 4.5
                for delta,size,c in [(1.47,radius,ink),(1.88,radius*.67,'FFE387'),(2.23,radius*.41,'1D3659')]:
                    p.draw('Eyespot',on(0,.70,back+delta),(.49,size*2,size*2),c,r@yaw(pi/2),2)
            else:
                for n in (-1,0,1):
                    p.draw('Pearl',on(n*width*.19,.86-.05*abs(n),back+1.3),
                           (.65,2.5,2.5),WHITE,r@yaw(pi/2),2)
            if j==1 and not top:
                oval(p,'Swallowtail',on(2,1.0,back),(4.5,17,1.35),ink,r@roll(-side*.36))
        p.bar('Antenna',center+(0,10,1),center+(side*8,24,2),1,ink,round=True)
        p.ball('Club',center+(side*8,24,2),1.45,ink)
    oval(p,'Abdomen',center+(0,-5,2),(6.2,31,5.8),'291A25',roll(0))
    p.ball('Head',center+(0,10,2.7),4,'2E1C23')
    p.bar('Mounting pin',(x,-18,16),(x,-18,29),1.8,STEEL,round=True)
    p.ball('Pin head',(x,-18,29.2),3.65,'E3931A',metal=True)
    p.ball('Pin glint',(x-1,-16.8,32.2),1.23,WHITE)


def mineral(p,j,x):
    dark,mid,lit=[
        ('532081','963CC2','DF93FA'),('A25812','E4990D','FFDB56'),
        ('066982','12BCBE','86F8F8'),('A31828','DE2833','FF7161'),
        ('AE977D','E9D8BE','FFFEF1')][j]
    # The sill's top is -106. Seat the sample shoe flat against the
    # shelf and the card, with a solid stone bed underneath the rough chips.
    p.draw('Sample foot',(x,-103,35),(86,6,29),'714028')
    p.draw('Brass inlay',(x,-99,35),(84,2,29),'ECAB47')
    p.draw('Stone bed',(x,-90,34),(77,16,27),'564133')
    for i in range(4):
        p.draw('Basalt',(x+17*i-25.5,-83+(i%2)*3,34.5),(21,20,22),
               ['695349','947965','554437','76604D'][i],roll((i-2)*.16)@yaw(.21))
    if j==1:
        for i,(u,v) in enumerate([(-24,-63),(0,-63),(24,-63),(-11,-39),(12,-39),(1,-15)]):
            p.draw('Pyrite',(x+u,v-4,34),(22,23,19),lit if i%2 else mid,roll(.24*sin(i*2))@yaw(.45)@pitch(.26))
        return
    for k,h in enumerate([(58,91,67),(),(66,105,46),(52,94,79),(71,101,60)][j]):
        r=roll((1-k)*.24+.035*sin(3*j))
        base=V((x+(k-1)*11,-80,32+(k%2)*7))
        for side in (-1,1):
            col=dark if side==1 else mid
            p.draw('Facet',base+r@(side*5,h/2,0),(10,h,15),col,r)
            axis=np.column_stack((side*r[:,2],r[:,1],-side*r[:,0]))
            p.draw('Point',base+r@(side*5,h+8,0),(15,16,10),mid if side==1 else lit,axis,3)
        p.draw('Flash',base+r@(-7,h*.6,7.8),(2,h*.58,.68),lit,r)



def mobile(m,x,z,n):
    # Three crossing rings of coloured wire on a common pin.
    p=mount(m,'Atom mobile '+str(n),x,746+(n%2)*47,z,.27+n*.71)
    bottom=CEILING-p.origin[1]
    p.disc('Ceiling plate',0,bottom-5,0,15,5,STEEL)
    p.disc('Ferrule',0,bottom-13,0,6,8,GOLD,metal=True)
    p.disc('Cord',0,0,0,1.25,bottom-3,DARK)
    for j in range(9):
        p.ball('Nucleus',(12*cos(2.4*j),j*4-16,12*sin(2.4*j)),15,[RED,BLUE,HONEY][j%3])
    for k,col in enumerate([TEAL,RED,BLUE]):
        r=roll(k*pi/3)@pitch(.39)
        def pos(a):
            return r@(114*cos(a),46*sin(a),0)
        for j in range(24):
            p.bar('Wire',pos(j*tau/24),pos((j+1)*tau/24),4.8,col,round=True)
        for j in range(2):
            u=pos(.44+n*.43+k*.7+j*pi)
            p.ball('Electron',u,12,GOLD)
            p.ball('Gleam',u+r@(2,4,8),4.5,CREAM)


def shade(hexcolor,factor):
    return ''.join(f'{int(int(hexcolor[k:k+2],16)*factor):02X}' for k in (0,2,4))


def stars(m):
    # Hanging constellations trace the outside flight lanes, clear of the central plume.
    for i,(x,z,a) in enumerate([(-902,-896,.05),(686,-908,-.3),(-913,913,.27),(820,917,-.2)]):
        p=mount(m,'Sky mobile '+str(i),x,CEILING,z,a)
        def point(j):
            return V(((j-3)*99,-41-72*sin(j*pi/6),0))
        for j in (0,6):
            p.disc('Wire',point(j)[0],-41,0,1.5,41,DARK)
            p.disc('Hook',point(j)[0],-5,0,9,5,STEEL)
        for j in range(7):
            if j:p.bar('Garland',point(j-1),point(j),3.2,EDGE,round=True)
            d=(16+(i+j)%2*7 if i<2 else 37+((i+j)*37)%80)
            at=point(j)-V((0,d,0))
            p.bar('String',point(j),at,1.5,EDGE,round=True)
            size=(17+5*(j%3)) if i<2 else 22+10*(j%3)
            col=[GOLD,TEAL,RED,HONEY,BLUE,CREAM][(i+j)%6]
            if (j+i)%3:
                p.draw('Coin',at,(4,size*.96,size*.96),col,yaw(pi/2),2)
                for k in range(5):
                    r=roll(k*tau/5+.2*j)
                    for s in (-1,1):
                        axes=np.column_stack((-s*r[:,2],s*r[:,0],-r[:,1]))
                        p.draw('Star',at+r@(size*.13*s,size*.645,0),(4.25,size*.26,size*.71),col if s==1 else shade(col,.76),axes,3)
            else:
                p.ball('Planet',at,size*.74,col)
                p.draw('Rings',at,(4,size*2.4,size*2.4),DYES[(2+i+j)%6],roll(pi*.59),2)


def desktop(m):
    for side in (-1,1):
        for column,x in enumerate((-900,0,900)):
            for end in (-1,1):
                # Separate stations either side of the sink, outside runway footprints.
                p=mount(m,'Desk kit '+str((side,column,end)),x,TABLE,side*1000+end*72,0 if side<0 else pi)
                j=column+(side>0)*3+(end>0)
                col=DYES[j%6]
                if j%3==0:
                    # A folded-plane sketch tucked against the book, clear of the launch strip.
                    sheet=V((37,.23,0))
                    p.draw('Loose sheet',sheet,(22,.4,36),WHITE)
                    for row in range(6):
                        p.draw('Rule',sheet+(0,.23,row*5-13),(20,.06,.26),'8FCFEA')
                    for a,b in [((-8,-5),(9,4)),((9,4),(-6,6)),((-6,6),(-4,2)),((-4,2),(-8,-5)),((-4,2),(9,4))]:
                        p.bar('Pilot sketch',sheet+(a[0],.33,a[1]),sheet+(b[0],.33,b[1]),.61,BLUE,depth=.12)
                    for k in range(3):
                        r=yaw((k-1)*.19)
                        p.draw('Notebook',(-5,3+k*6,0),(61,5.3,38),CREAM,r)
                        for y in (.45,5.55):p.draw('Cover',(-5,y+6*k,0),(63,.8,39),DYES[(k+j)%6],r)
                        p.draw('Binding',V((-5,3+6*k,0))+r@(-30,0,0),(4,6,39),DARK,r)
                    p.draw('Bookplate',V((-5,18.4,0))+r@(3,0,1),(29,.8,15),CREAM,r)
                    for v in (-2,2):p.draw('Ruled',V((-5,18.95,0))+r@(3,0,v),(21,.4,.65),TEAL,r)
                elif j%3==1:
                    p.disc('Cup',-12,0,0,14,32,col)
                    print_face(p,24,(-12,16,14.2),19,19)
                    p.bar('Pencil',(-15,32,-5),(-28,64,-6),4.6,'FFBB17',round=True)
                    p.bar('Pencil wood',(-28,64,-6),(-29,68,-6),3.6,'F2BE7E',round=True)
                    p.bar('Graphite',(-29,68,-6),(-30,70,-6),1.8,DARK,round=True)
                    p.disc('Rim',-12,30,0,15,3,CREAM)
                    p.disc('Inside',-12,33,0,12,.8,DARK)
                    for k in range(5):
                        a=tau*k/5
                        b=V((-12+cos(a)*7,29,sin(a)*7))
                        t=b+V((cos(a)*7,22+k*3,sin(a)*7))
                        p.bar('Marker',b,t,5.7,WHITE,round=True)
                        p.bar('Cap',t,t+(t-b)*.27,6.05,DYES[(j+k)%6],round=True)
                        p.bar('Clip',t+(0,-2,3.3),t+(t-b)*.21+(0,0,3.3),1.55,DYES[(j+k)%6])
                    p.draw('Rubber',(21,4,0),(25,8,14),'FF8870',yaw(.25))
                    p.draw('Sleeve',(21,4,0),(14,8.8,14.8),BLUE,yaw(.25))
                else:
                    p.draw('Slide box',(0,3,0),(66,6,28),MAPLE)
                    for k in range(4):
                        u=15*k-22.5
                        h=14+(k*11+j)%15
                        p.disc('Sample',u,6,0,6,h,DYES[(j+k)%6])
                        p.disc('Glass',u,h+6,0,6,6,'ADE7EE',fade=.53)
                        p.disc('Stopper',u,h+12,0,6.5,5,STEEL)
                        p.draw('Identification',(u,14,5.85),(8,7,.67),WHITE)
                    for s in (-1,1):p.draw('Lip',(0,8,13*s),(66,4,2),EDGE)


def kites(m):
    # Folded classroom flight experiments. Use open air between the lights,
    # leaving the crater, the fan columns and the moving planets clear.
    for i,(x,y,z) in enumerate([(-448,895,-686),(-291,891,-795),(-174,886,-902),
                                (491,796,260),(612,852,91),(823,794,-170)]):
        p=mount(m,'Kite '+str(i),x,y,z,.47 if x<0 else -2.67)
        size=(.76,.64,.66,1,.68,.84)[i]
        r=roll(.39 if i%2 else -.42)@pitch(-.54)
        top=r@(0,54*size,0)
        p.bar('Thread',top,(top[0],CEILING-y,top[2]),1.7,DARK,round=True)
        p.disc('Clip',top[0],CEILING-y-3,top[2],6,3,STEEL)
        for s in (-1,1):
            for t,length in [(1,54),(-1,91)]:
                axes=np.column_stack((-s*t*r[:,2],s*r[:,0],-t*r[:,1]))
                p.draw('Sail',r@(s*31*size,t*length*.5*size,0),(2,62*size,length*size),
                       DYES[(i+(0 if t*s>0 else 2))%6],axes,3)
        p.bar('Bow',r@(-62*size,0,1),r@(62*size,0,1),3,CREAM,round=True)
        p.bar('Spine',top,r@(0,-91*size,0),3,EDGE,round=True)
        for j in (-1,1):
            p.bar('Bamboo spar',r@(-62*size,0,j*2),r@(62*size,0,j*2),2.55,'DFAC5A',round=True)
            p.bar('Bamboo strut',top+r@(0,0,j*2),r@(0,-91*size,j*2),2.55,'DFAC5A',round=True)
            p.ball('Knot',r@(0,0,j*3),4.3,CREAM)
        last=r@(0,-91*size,0)
        for j in range(1,7 if i<3 else 11):
            pt=r@(17*sin(j*.69)*size,(-91-12*j)*size,-j*6*size)
            p.bar('Tail',last,pt,3.4,CREAM,round=True)
            if j%3==2:
                p.ball('Tail tie',pt,4,DYES[(i+j)%6])
                for s in (-1,1):
                    for h in (-1,1):
                        axes=np.column_stack((-s*h*r[:,2],h*r[:,1],s*r[:,0]))
                        p.draw('Ribbon',pt+r@(s*9,h*4,0),(3,8,17),DYES[(i+j)%6],axes,3)
            last=pt


def dress(m):
    room_sign(m)
    walls(m)
    for i,(x,z) in enumerate([(-1210,-361),(1170,384),(-1190,363),(1195,-403)]):
        mobile(m,x,z,i)
    stars(m)
    kites(m)
    desktop(m)
