"""Static classroom displays. Coordinates match the Science Lab flight plan."""
from math import cos, sin, pi, tau
import numpy as np
from layout import LIFT_LIGHTS, RISE, POSTER
from graphics import decal
from parts import V, yaw
from classroom import oval
from north import Project, pitch, roll, SHINE, INK, TAPE, GLAZE, FIRE
from south import trio, funnel, battery, hut

STEEL, CHROME, SLATE, RUBBER='98A4AE','D4DDE1','647785','313039'
BLUE, RED, GOLD, GREEN='0173C9','E83127','FFC713','41AE36'
BONE, IVORY, BRASS, WHITE='EFCDA4','FFE6BE','BC8B5E','FAF3E7'


def display(m,name,x,y,z,h=100,turn=0):
    p=Project(m,name,x,z,h,turn)
    p.origin[1]=y
    return p


def path(p,name,points,d,c,**kw):
    for a,b in zip(points,points[1:]):
        p.bar(name,a,b,d,c,round=True,**kw)


def goggles(m):
    p=display(m,'Safety goggles station',-40,110,-560,140)
    purple='793397'
    p.draw('Yellow carton',(0,31.14,-1.3),(53.5,62.28,31.31),GOLD,solid=True)
    p.draw('Lid',(0,65.37,-1.43),(56.62,6.37,33.67),BLUE,solid=True)
    for s in (-1,1):
        z=14.46 if s>0 else -17.03
        p.draw('Diagonal stripe',(0,31.1,z),(8.4,72.91,.36),FIRE,roll(-.71))
        for sign in (-1,1):
            p.draw('Folded corner',(sign*27.34,65.49,z),(1.11,5.48,1.41),TAPE,roll(-.14*sign))
    for i,col in enumerate((RED,GREEN,BLUE)):
        x=(i-1)*17.03
        p.draw('Frame',(x,28.64,14.7),(12.24,12.33,.8),col)
        p.draw('Window',(x,28.64,15.33),(9.92,10.12,.6),INK)
        p.draw('Reflection',(x,28.64,15.71),(.89,8.5,.32),'5590D4',roll(-.7))
    for s in (-1,1):
        for j in range(4):
            p.draw('Brick jamb',(s*7.02,1.97+j*3.93,16),(5.33,3.84,4),BLUE)
    p.draw('Door',(0,7.9,15.24),(8.83,15.72,1.33),INK)
    p.draw('Lintel',(0,16.55,16.32),(20.16,3.08,4.43),FIRE)
    p.draw('Step',(0,1.64,18.93),(14.2,3.28,6.44),GREEN)
    for x in (-7.08,-2.36,2.36,7.08):
        p.disc('Stud',x,18,16.42,1.6,1.31,FIRE)
        if abs(x)<5:p.disc('Stud',x,3.24,19.73,1.54,1.23,GREEN)
    # Broad one-piece safety shield with a pinched bridge. The red stripe shows through it.
    p.draw('Clear brow',(0,55.1,16.03),(46.8,9.41,3.3),GLAZE,fade=.78)
    for s in (-1,1):
        p.draw('Lens',(s*14.48,45.25,16.03),(18.33,10.58,3.31),GLAZE,fade=.78)
        for i in range(2):
            p.draw('Glint',(s*17.2+2.18*i,55.06,17.85),(1.16,4.75-i,.34),SHINE,roll(-.35),fade=.36)
        rim=[(0,59.7),(17.43,59.7),(21.1,59.24),(24.43,56.58),(25.65,52.08),
             (25.65,47.14),(24.3,43.17),(21.7,40.72),(18.27,40.08),(8.7,40.08),
             (6.44,40.78),(3.19,45.58),(1.91,46.43),(0,46.78)]
        path(p,'Goggle rim',[(s*x,y,16.4) for x,y in rim],2.23,BLUE)
        p.draw('Strap',(s*27.1,49.27,-.69),(1.39,7.85,34.46),BLUE)
        for z in (-18.43,16.51):
            p.draw('Tape',(s*25.28,49.33,z),(6.27,7.6,3.28),TAPE)
            for sign in (-1,1):
                p.draw('Stitch',(25.28*s,49.4,z+1.78*(1 if z>0 else -1)),(.4,6.73,.31),
                       WHITE,roll(.53*sign))
    p.draw('Elastic',(0,49.2,-18.12),(52.2,7.33,2.21),BLUE)
    p.draw('Buckle',(0,49.2,-19.84),(8.31,9.71,1.59),'0CABF2')
    p.draw('Buckle inset',(0,49.2,-20.77),(5.7,7.21,.98),INK)
    p.draw('Buckle bar',(0,49.2,-21.47),(1.32,7.53,.55),BLUE)
    p.draw('Hatch',(0,24.13,-18.61),(32.89,25.2,3.41),BLUE)
    for s in (-1,1):
        p.draw('Clip',(s*14,24.14,-20.68),(7.27,4.73,1.77),FIRE)
        for y in (14.35,24.14,34.02):
            p.ball('Fastener',(s*13,y,-21.22),1.02,'E7B66C',metal=True)
    for j,c in enumerate((GREEN,GOLD,RED)):
        p.draw('Vent',(0,19.64+4.86*j,-20.44),(15.33,2.25,.56),INK)
        p.ball('Indicator',(-22,20+6*j,-17.67),2.18,c)
    # Two fuzzy pipe cleaners and the crimped foil reflector on a candy striped straw.
    for s,c,bobble in [(-1,BLUE,GOLD),(1,'FF7D19','FB218B')]:
        p.disc('Socket',s*16.75,68.48,0,3.1,3.05,purple)
        p.bar('Aerial',(16.75*s,71,0),(18.07*s,89.21,0),2.38,c,round=True)
        for j in range(8):
            p.disc('Fluff',s*(16.91+.162*j),71.72+2.04*j,0,1.54,1.11,c)
        p.ball('Pom pom',(18.07*s,90.33,0),2.87,bobble)
    p.disc('Mount',0,68.55,0,5.07,2.95,purple)
    p.disc('Straw',0,71.5,0,1.91,13.31,FIRE)
    for j in range(3):
        p.bar('Wrap',(-2,72.2+4.33*j,0),(2,75.3+4.33*j,0),1.77,WHITE,depth=4.07)
    pivot=V((0,86.22,2.81))
    axis=pitch(-.61)
    p.draw('Foil center',pivot,(2.35,12.11,12.11),STEEL,axis@yaw(pi/2),kind=2,metal=True)
    for i in range(18):
        r=axis@roll(i*tau/18)
        p.draw('Crimp',pivot+r@V((0,8.35,4.08)),(3.89,9.55,.94),
               (CHROME,STEEL)[i%2],r@pitch(.991),metal=True)

def skeleton(m):
    p=display(m,'Classroom skeleton',-1250,0,-430,254,pi/2)
    # Four rubber casters swivel beneath the circular wood stand.
    p.disc('Plinth',0,8.03,0,15.05,4.5,BONE,solid=True)
    p.disc('Bevel',0,12.42,0,14.85,.48,IVORY)
    for t,x,z in ((0,0,12.2),(pi,0,-12.2),(pi/2,13.78,0),(-pi/2,-13.78,0)):
        r=yaw(t)
        wheel=V((x,3.17,z))
        p.draw('Rubber wheel',wheel,(2.38,6.34,6.34),RUBBER,r,kind=2,solid=True)
        for s in (-1,1):
            p.draw('Fork',wheel+r@V((1.54*s,2.58,0)),(.7,5.4,2.82),BRASS,r)
            p.draw('Axle',wheel+r@V((s*1.96,0,0)),(.45,1.4,1.4),CHROME,r,kind=2)
    p.disc('Pedestal',0,12.8,0,3.1,1.19,SLATE)
    p.disc('Rod',0,13.83,0,.94,39.88,STEEL,solid=True,metal=True)
    p.bar('Spinal brace',(0,53,0),(0,59.44,-2.39),1.89,STEEL,round=True,metal=True)
    def bone(a,b,w):
        p.bar('Bone',a,b,w,BONE,round=True,solid=w>1.4)
        for q in (a,b):p.ball('Joint',q,w*.72,IVORY)
    # The vertebrae follow a shallow S in profile.
    p.disc('Backbone',0,54,-2.39,1.26,36.27,BONE,solid=True)
    for j in range(19):
        h=54.6+1.87*j
        d=-2.56+1.27*cos((h-58)*.27)
        p.disc('Vertebra',0,h,d,2.01-.026*j,1.43,IVORY)
        p.ball('Process',(0,h+.77,d-1.58),.81,BONE)
    p.draw('Breastbone',(0,74.8,4.58),(2.6,8.61,1.4),IVORY)
    for side in (-1,1):
        def q(x,y,z):return (side*x,y,z)
        # Paired tapering ribs wrap around a hollow chest and meet at the sternum.
        for j,w in enumerate([5.52,6.63,7.12,7.27,7.02,6.46,5.75]):
            h=78.87-j*1.92
            lift=0 if j<3 else (j-3)*1.21
            path(p,'Rib',[q(0,h,-3.31),q(.72*w,h-.6,-4.19),q(w,h-1.26,-.52),
                          q(.91*w,h-1.42,2.65),q(.57*w,h-.87,4.82),q(.55,h+lift,4.54)],
                 .89 if j<5 else .74,IVORY)
        p.draw('Shoulder blade',q(5.11,76.08,-4.21),(4.78,6.98,1.61),BONE,roll(-side*.43))
        bone(q(.84,79.7,4.27),q(8.85,81,1.06),1.03)
        bone(q(9.14,78.86,0),q(10.46,65.36,-.18),1.93)
        p.ball('Shoulder',q(9.14,79.02,0),1.98,IVORY)
        p.ball('Elbow',q(10.46,64.98,-.16),1.72,BONE)
        for k in (-1,1):
            bone(q(10.43+k*.78,64.35,-.18),q(11.59+k*.97,53.56,.67),.97)
        p.draw('Wrist',q(11.66,52.27,.75),(3.33,1.82,1.5),BONE)
        for j in range(5):
            a=j-2
            path(p,'Finger',[q(11.6+.64*a,52.03,.81),q(11.79+1.16*a,49.12,1.15),
                             q(11.63+1.39*a,45.76+.68*abs(a)+1.1*(j==0),.49)],.65,IVORY)
        # Open pelvic arch, angled femurs, patella, and paired lower leg bones.
        p.draw('Ilium',q(5.19,58.78,-3.13),(4.95,6.58,7.32),BONE,roll(-side*.3),kind=0)
        path(p,'Pelvic arch',[q(0,59,-1.3),q(5.04,58.17,-1.45),q(5.95,54.32,.23),
                              q(2.69,52.26,1.59),q(0,53.71,2.52),q(1.2,56.68,-1.47)],1.58,IVORY)
        bone(q(5.99,53.28,.12),q(4.13,37.49,1.09),2.08)
        p.ball('Knee',q(4.15,37.26,1.64),1.89,IVORY)
        bone(q(4.26,35.62,.44),q(4.39,18.1,.08),1.81)
        bone(q(5.94,35.42,.37),q(5.37,18.1,-.16),.78)
        p.ball('Ankle',q(4.57,16.65,.19),1.99,BONE)
        p.draw('Heel',q(4.62,14.49,.39),(3.65,3.19,5.56),IVORY,kind=0)
        for j in range(5):
            a=j-2
            path(p,'Toe',[q(4.8+.61*a,15.72,1.22),q(5.66+.86*a,14.05,4.84),
                          q(6.87+.93*a,13.54,8.24-.63*j)],1.07-.061*j,IVORY)
    # Rounded cranium above a separate face, mandible and recessed sockets.
    p.draw('Cranium',(0,93.21,-.57),(11.53,12.34,12.31),IVORY,kind=0,solid=True)
    p.draw('Face',(0,91.59,3.36),(10.65,8.92,7.58),BONE,kind=0,solid=True)
    p.draw('Jaw',(0,85.73,4.27),(6.41,4.31,5.24),BONE,kind=0)
    for s in (-1,1):
        p.draw('Orbit',(s*2.41,92.09,6.54),(3.96,4.04,1.22),'73523C',yaw(.39*s),kind=0)
        p.draw('Recess',(s*2.38,92.04,6.92),(3.33,3.42,.91),'432F24',yaw(.39*s),kind=0)
        p.draw('Cheek',(s*3.73,89.92,5.18),(2.89,1.96,2.31),IVORY,kind=0)
        p.bar('Mandible',(s*4.38,90.34,2.97),(s*2.57,86.09,5.21),1.4,BONE,round=True)
        p.draw('Nasal notch',(.48*s,89.74,6.72),(.87,1.94,.64),'593B28',roll(.32*s),kind=0)
    for i in range(6):
        x=(i-2.5)*.83
        p.draw('Tooth',(x,87.98,6.78-.12*x*x),(.71,1.46,.92),IVORY)
    p.disc('Hook',0,98.85,0,1.04,1.15,SLATE,metal=True)


def molecule(m):
    p=display(m,'Hanging molecule',350,380,-150,136)
    atoms=[
        # X, height above the bottom hydrogen, Z, radius, finish, parent atom
        (-.89,51.18,0,8.55,'292322',None),(-.89,28.04,0,8.56,'292322',0),
        (-.89,72.4,0,7.87,RED,0),(-21.4,51.34,0,7.14,BLUE,0),(19.2,51.18,0,7.04,RED,0),
        (-19.6,18.17,0,7.1,RED,1),(17.8,18,0,7.21,BLUE,1),
        (-32,63,0,4.95,WHITE,3),(-32.2,41.8,3.61,4.73,WHITE,3),
        (32.4,51.2,0,4.57,WHITE,4),(-.84,10.61,0,4.4,WHITE,1),
        (-19.6,4.6,0,4.55,WHITE,5),(10.4,4.83,0,4.56,WHITE,6),
        (25.8,4.79,0,4.51,WHITE,6),(-32.2,41.8,-3.61,4.73,WHITE,3)]
    for x,h,z,r,col,parent in atoms:
        if parent is not None:
            p.bar('Bond',atoms[parent][:3],(x,h,z),3.91,WHITE,round=True)
        p.ball('Atom',(x,h,z),r,col,solid=True)
    path(p,'Hanging loop',[(-.89,78,-4.3),(-.89,94,-4.3),(-.89,99,-3),(-.89,100,0),
                           (-.89,99,3),(-.89,94,4.3),(-.89,78,4.3)],.75,STEEL)
    p.disc('Thread',-.89,99.93,0,.41,240/1.36-99.93,SLATE)


def dna(m):
    p=display(m,'DNA helix',-380,340,260)
    # Both longitudinal chains are connected. Every base pair spans the helix in 3D.
    prev=None
    for i in range(16):
        d=V((30*cos(i*.7),0,30*sin(i*.7)))
        mid=V((0,180-12*i,0))
        pair=(mid+d,mid-d)
        for j,col in enumerate((RED,BLUE)):
            pt=pair[j]
            p.ball('Backbone',pt,8,col,solid=True)
            if prev is not None:p.bar('Helix',prev[j],pt,4.7,col,round=True)
            else:p.bar('Bridle',pt,(0,202,0),1.51,SLATE,round=True)
            pigment=[(GREEN,GOLD),('9A4DC5','12C3C5'),(GOLD,GREEN),('12C3C5','9A4DC5')][(i*7+i//3)%4][j]
            p.bar('Rung',pt,mid,4.43,WHITE,round=True)
            p.bar('Base pair',mid+.11*(pt-mid),mid+.52*(pt-mid),5.36,pigment,round=True)
        prev=pair
    p.disc('Connector',0,200,0,3.41,4.1,STEEL,metal=True)
    p.disc('Thread',0,204,0,1.22,76,SLATE)
    p.disc('Anchor plate',0,276,0,10,4,STEEL,metal=True)
    for y,h in [(-21,0),(196,180)]:
        p.disc('Beech hub',0,y,0,14,6,'E8AC61')
        p.disc('Brass lip',0,y+4,0,14.5,2,BRASS)
        for s in (-1,1):
            a=0 if h else 15*.7
            p.bar('Hub support',(0,y+3,0),(30*s*cos(a),h,30*s*sin(a)),2.7,BRASS,round=True)


def cradle(m):
    p=display(m,'Planet cradle',0,368,380)
    for s in (-1,1):
        p.draw('Rail',(0,233,s*40),(380,6,6),SLATE,solid=True,metal=True)
        p.draw('Brace',(s*150,233,0),(6,6,80),SLATE,metal=True)
        for a in (-1,1):
            p.disc('Hanger',s*150,236,a*40,2,16,STEEL,metal=True)
            p.disc('Bolt',s*150,249,a*40,5,3,SLATE,metal=True)
            p.draw('Ceiling bracket',(s*150,250,a*40),(28,4,23),STEEL,metal=True)
            for k in (-1,1):
                p.disc('Bolt head',s*150+k*10,246,a*40,2.4,2,SLATE,metal=True)
            p.ball('Cap nut',(s*190,233,a*40),5,BRASS,metal=True)
    for i,(col,light,dark) in enumerate([
        ('E2A948','FFD87D','BE7941'),('247CCC','62BC6B','397B51'),('D94E35','E78454','AB4231'),
        ('C48857','ECC995','9C6545'),('8757B7','AC86D9','5E4088')]):
        x=(i-2)*60
        start=len(m.parent)
        p.ball('Planet',(x,0,0),30,col,solid=True)
        for s in (-1,1):
            p.bar('Wire',(x,26,4.49*s),(x,232,40*s),1.84,RUBBER,round=True)
            p.bar('Collar',(x-4,233,40*s),(x+4,233,40*s),11,BRASS,round=True,metal=True)
        p.disc('Eyelet',x,27.8,0,5.87,3.1,SLATE)
        if i in (0,3,4):
            for j,h in enumerate((-13,-6,6,15)):
                thick=(3,2,3,1.7)[j]
                r=(30**2-h**2)**.5
                p.disc('Paint stripe',x,h-thick/2,0,r+.86,thick,light if j%2 else dark)
        else:
            for j in range(10):
                a=yaw(j*2.36)
                h=13*sin(1.96*j)
                u=V((x,h,0))+a@V((0,0,(29.22**2-h*h)**.5))
                oval(p,'Patch',u,(9+6*(j%2),12,3.44),dark if j%3==0 else light,a@pitch(-h/30)@roll(j))
        if i==1:
            for j in range(6):
                r=yaw(j*1.2)
                h=14*cos(j*1.4)
                oval(p,'Cloud',V((x,h,0))+r@(0,0,(30**2-h*h)**.5),(14,4.6,2.7),WHITE,r@pitch(-h/30))
        if i in (0,4):
            # The collar is the fixed hinge. All other parts share its pivot.
            for child in list(m.parent)[start:]:
                label=child.find('Properties/string[@name="Name"]')
                if label.text!='Collar':
                    label.text=('West ' if i==0 else 'East ')+label.text


def banner(m):
    p=display(m,'Hanging periodic table',-700,490,-300)
    sheet=m.part('Canvas',(-700,490,-300),(316,137,2),'FFFAEB')
    for face in [2,5]:
        decal(sheet,POSTER,face)
    for s in (-1,1):
        p.bar('Hem',(-162,68.5*s,0),(162,68.5*s,0),4.14,BRASS,round=True)
        p.disc('Thread',s*126,68.5,0,.81,61.5,SLATE)
        p.disc('Ceiling anchor',s*126,126,0,4,4,BRASS)


def plant(m):
    # On a plinth between the bench and rear cupboard.
    p=display(m,'Corner plant',950,0,1170)
    p.disc('Stool seat',0,50,0,31,6,'A86638',solid=True)
    for i in range(4):
        a=yaw((i+.5)*pi/2)
        p.bar('Stool leg',a@V((0,.6,29)),a@V((0,52,21)),5.72,'905531',round=True,solid=True)
        foot=a@V((0,0,29))
        p.disc('Rubber foot',foot[0],0,foot[2],3.15,1.73,RUBBER)
        p.bar('Brace',a@V((0,20,26)),a@V((26,20,0)),3.43,'A86638',round=True)
    p.disc('Saucer',0,56,0,27,4,'993D27')
    for j in range(5):
        p.disc('Terracotta',0,60+j*8,0,20+j*1.84,8,'B95F39',solid=True)
    p.disc('Rim',0,98,0,30,8,'D77B48')
    p.disc('Soil',0,104.2,0,26,2.41,'502B23')
    for i in range(29):
        a=yaw(i*2.4)
        h=46+(i*17)%72
        spread=44-.22*(h-46)+4*sin(i*1.7)
        def leafpoint(u,y):
            pt=a@V((0,106+y,u))
            # Keep all leaves in front of the back cabinet glass.
            pt[2]*=.71
            return pt
        pts=[leafpoint(6,0),leafpoint(spread*.47,h*.62),leafpoint(spread*.77,h*.88),
             leafpoint(spread,h*(.75 if h<70 else 1))]
        col=['315C2B','40843B','55933B','436C27','73A444'][i%5]
        for j,(v,w) in enumerate(zip(pts,pts[1:])):
            axis=(w-v)/np.linalg.norm(w-v)
            lateral=a[:,0]
            normal=np.cross(axis,lateral)
            normal/=np.linalg.norm(normal)
            mat=np.column_stack((axis,np.cross(normal,axis),normal))
            oval(p,'Blade',(v+w)*.5,(np.linalg.norm(w-v)*1.31,[6.2,10.8,6.1][j],2.3),col,mat)


def cabinet(m):
    # Back at Z 1295, against the five-stud baseboard. Face the aisle.
    p=display(m,'Supply cabinet',1330,0,1250,turn=pi)
    p.draw('Enamel case',(0,190,-3),(160,380,84),STEEL,solid=True,metal=True)
    p.draw('Plinth',(0,7,40),(158,14,7),SLATE)
    p.draw('Crown',(0,374,42),(160,12,6),CHROME)
    for s in (-1,1):
        p.draw('Door',(39.53*s,191,41),(77.58,352,6),'A9B6BF',metal=True)
        p.draw('Inset',(39.53*s,191,44),(68,331,2),STEEL)
        for h in [51,63,75,311,323,335]:
            p.draw('Vent',(39.53*s,h,45.24),(47,4,1.26),SLATE)
            p.draw('Louver',(39.53*s,h+2.71,46),(49,3.78,3.1),CHROME,pitch(.31))
        for h in (51,190,330):p.disc('Hinge',76*s,h-10,44,2.38,20,SLATE,metal=True)
        path(p,'Handle',[(11*s,160,44),(11*s,160,54),(11*s,199,54),(11*s,199,44)],4,SLATE,metal=True)
        p.draw('Card holder',(s*39,276,46),(44,21,2.2),SLATE)
        p.draw('Card',(s*39,276,47.34),(40,17,1.15),TAPE)
        for j in range(2):
            p.draw('Ink',(s*39,272+j*7,48.13),(28-7*j,2,.61),RUBBER)


def ladder(m):
    p=display(m,'Rolling ladder',1350,0,400)
    for s in (-1,1):
        x=38*s
        p.draw('Roller',(x,9,14),(7,18,18),RUBBER,kind=2,solid=True)
        p.draw('Hub',(x,9,14),(8,9,9),STEEL,kind=2)
        p.bar('Ladder',(x,10,13.7),(x,316,-114),7,STEEL,depth=9,solid=True,metal=True)
        p.draw('Rear roller',(x,9,-156),(7,18,18),RUBBER,kind=2,solid=True)
        p.draw('Rear hub',(x,9,-156),(8,9,9),STEEL,kind=2)
        p.bar('Rear leg',(x,10,-156),(x,306,-110),6,STEEL,solid=True,metal=True)
        p.bar('Stay',(x,80,-15),(x,80,-145),5,SLATE,solid=True)
        p.bar('Handrail',(x,102,0),(x,313,-87),4.25,SLATE,round=True,metal=True)
        for h,z in [(102,0),(313,-87)]:p.bar('Standoff',(x,h,z),(x,h,z-29),5,STEEL,round=True)
    for j in range(6):
        z=-j*20
        h=43+j*48
        p.draw('Ladder rung',(0,h,z),(70,6,30),CHROME,solid=True,metal=True)
        for k in (-1,0,1):p.draw('Tread',(0,h+3.42,z+6*k),(64,.99,3),SLATE)
        for s in (-1,1):
            p.draw('Bolt',(s*41.45,h,z),(2.28,4.38,4.38),RUBBER,kind=2)


def rings(m):
    p=display(m,'Retort stand',-260,0,760)
    p.draw('Iron foot',(-40,5,0),(120,10,80),RUBBER,solid=True,metal=True)
    p.disc('Post',0,10,0,6,380,STEEL,metal=True,solid=True)
    p.disc('Heel',0,10,0,13,11,SLATE,metal=True)
    for h in (143,243,343):
        p.disc('Clamp',0,h-8,0,10,16,SLATE,metal=True)
        p.bar('Screw',(0,h,0),(18,h,0),4.3,CHROME,round=True)
        p.bar('Toggle',(15,h,-9),(15,h,9),3.72,RUBBER,round=True)
        p.draw('Arm',(-27,h,0),(54,6,6),STEEL,solid=True)
        m.ring('Dive ring',(-360,h,760),46,9,SLATE,n=20,material=1088)


def extinguisher(m):
    # The northwest corner of the volcano table faces the magnet lane.
    p=display(m,'Fire extinguisher',-235,108+RISE,-143,145,turn=pi)
    p.draw('Bracket',(0,29,-19),(14,58,5),SLATE,metal=True)
    p.draw('Rubber mat',(0,.6,0),(42,1.2,44),SLATE)
    p.draw('Backplate',(0,37,-22),(38,72,2),WHITE,metal=True)
    for s in (-1,1):
        p.draw('Reflective stripe',(s*17,37,-20.8),(2,70,.6),RED)
        p.draw('Heel stop',(s*17,3,0),(1.5,5,29),STEEL,metal=True)
        p.draw('Carry rail',(s*17,27,-14),(1.6,4,15),STEEL,metal=True)
    p.draw('Safety cross',(0,66,-20.8),(10,3,.6),RED)
    p.draw('Safety cross',(0,66,-20.8),(3,10,.62),RED)
    p.disc('Tank',0,2,0,16,54,'D82524',solid=True)
    p.disc('Base',0,0,0,16.22,4,RUBBER)
    p.draw('Dome',(0,55,0),(32,15,32),RED,kind=0,solid=True)
    p.disc('Valve',0,61,0,5.81,9,RUBBER)
    p.draw('Grip',(6,69,0),(25,3.66,5),RUBBER,roll(.22))
    p.draw('Lever',(7,73.8,0),(22,2.43,5),SLATE,roll(.31))
    p.bar('Gauge',(0,65,4),(0,65,8),7.2,RUBBER,round=True)
    p.bar('Dial',(0,65,8),(0,65,8.55),5.65,WHITE,round=True)
    p.draw('Needle',(0,65,8.92),(.64,3.1,.38),RED,roll(.48))
    path(p,'Hose',[(-4,66,0),(-14,70,0),(-21,65,0),(-22,47,0),(-21,26,0)],2.39,RUBBER)
    p.bar('Elbow',(-21,26,0),(-21,20,3),4.8,RUBBER,round=True)
    p.bar('Nozzle',(-21,20,3),(-21,24,13),6,RUBBER,round=True)
    p.bar('Mouth',(-21,24,13),(-21,24.8,15),7.3,SLATE,round=True)
    for i in range(-2,3):
        a=yaw(i*.243)
        p.draw('Label',a@V((0,31,16)),(3.98,29,.44),WHITE,a)
    p.draw('Charge plate',(0,31,16.45),(15,25,.85),RUBBER)
    for j in range(5):
        p.draw('Charge '+str(j+1),(0,22+j*4.5,17),(12,3.1,.6),'65FFAC')


def cart(m,name,x,z,turn=0):
    p=display(m,name,x,0,z,turn=turn)
    # Leave Y36 to 104 clear through the middle of the cart.
    for h in (33,107+RISE):
        p.draw('Shelf',(0,h,0),(200,6,120),STEEL,solid=True,metal=True)
        for s in (-1,1):
            p.draw('Folded edge',(0,h,59.9*s),(198,4.4,1.56),CHROME,metal=True)
            p.draw('Side seam',(99.7*s,h,0),(1.8,4.4,118),SLATE,metal=True)
    for s in (-1,1):
        for t in (-1,1):
            a,b=94*s,54*t
            p.disc('Upright',a,17,b,3.25,93+RISE,STEEL,metal=True,solid=True)
            p.disc('Caster',a,13,b,4.54,7.67,SLATE)
            p.draw('Wheel',(a,8,b),(6.76,16,16),RUBBER,kind=2,solid=True)
            p.draw('Hub',(a,8,b),(8.7,7.5,7.5),CHROME,kind=2,metal=True)
            p.disc('Cap',a,109.96+RISE,b,3.64,1.71,CHROME)
    path(p,'Handle',[(94,110+RISE,-54),(94,125+RISE,-54),(94,125+RISE,54),(94,110+RISE,54)],5.38,STEEL,metal=True)
    p.bar('Grip',(94,125+RISE,-32),(94,125+RISE,32),6.61,RUBBER,round=True)


def carts(m):
    cart(m,'North cart',0,-560)
    with m.raised(RISE):goggles(m)
    hut(m,x=46,y=110+RISE,z=-560,h=90)
    cart(m,'South cart',0,540)
    funnel(m,-40,540,132,110+RISE,pi)
    trio(m,49,540,102,110+RISE,pi)
    cart(m,'West cart',-1200,520,pi/2)
    for offset in (-50,0,50):
        battery(m,-1200,520+offset,112,110+RISE,pi/2)


def extras(m):
    for make in (cabinet,ladder,rings,skeleton,extinguisher):
        make(m)
    m.group('Plant riser')
    m.cyl('Stand',950,0,1170,35,RISE,'AD7245')
    with m.raised(RISE):plant(m)
    with m.raised(LIFT_LIGHTS):
        for make in (cradle,dna,molecule,banner):
            make(m)
    carts(m)
