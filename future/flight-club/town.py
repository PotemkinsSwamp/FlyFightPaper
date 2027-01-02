"""Artist layout in pilot units. The game map is a read-only backdrop at its original scale."""
from build import CACHE,E,group,prop
import math
from math import sin,cos,pi,radians as deg
V=(0,0,0)
wood='ae6636'; oak='e0a05a'; card='c38345'; edge='834324'; cream='fff0cd'; ivory='fffaf1'
navy='172f50'; blue='1760af'; sky='51baf4'; sun='ffcd25'; red='e6382d'; jade='34b988'; teal='14716d'; ink='2d1c18'
black='28343f'; lime='a4d137'; grey='92a4b3'
def mul(a,b):
    return tuple(sum(a[i*3+k]*b[j+3*k] for k in range(3)) for i in range(3) for j in range(3))
def rotation(ax,ay,az):
    a,b,c=map(deg,(ax,ay,az))
    return mul(mul((cos(b),0,sin(b),0,1,0,-sin(b),0,cos(b)),(1,0,0,0,cos(a),-sin(a),0,sin(a),cos(a))),(cos(c),-sin(c),0,sin(c),cos(c),0,0,0,1))
class Scene:
    yaw=0
    def __init__(self,name):
        self.name=name
        self.xml=E.Element('roblox',version='4')
        self.base=group(name,self.xml)
        self.origin=V
        self.module('Ground')
    def module(self,label):
        self.parent=group(label,self.base);self.origin=V
    def part(self,name,x,y,z,w,h,d,col,angles=V,kind=1,mat=272,solid=False,alpha=0):
        assert min(w,h,d)>0
        ps=group(name,self.parent,'Seat' if name=='Sit' else 'Part').find('Properties')
        for k,yes in [('Anchored',True),('CanCollide',solid),('CanTouch',name=='Sit'),('CanQuery',solid),('CastShadow',alpha==0)]:
            prop(ps,'bool',k,str(yes).lower())
        if name!='Sit':prop(ps,'token','shape',kind)
        prop(ps,'token','Material',mat)
        if self.yaw:
            t=deg(self.yaw)
            x,z=x*cos(t)+z*sin(t),z*cos(t)-x*sin(t)
            angles=(angles[0],angles[1]+self.yaw,angles[2])
        prop(ps,'float','Transparency',alpha)
        prop(ps,'Color3uint8','Color3uint8',0xff000000+int(col,16))
        for name2 in ['TopSurface','BottomSurface']:prop(ps,'token',name2,0)
        cf=E.SubElement(ps,'CoordinateFrame',name='CFrame')
        size=E.SubElement(ps,'Vector3',name='size')
        for k,v,j,l in zip('XYZ',(x,y,z),self.origin,(w,h,d)):
            E.SubElement(cf,k).text=str(round(v+j,5))
            E.SubElement(size,k).text=str(round(l,5))
        for k,v in enumerate(rotation(*angles)):E.SubElement(cf,'R%d%d'%(k//3,k%3)).text=str(round(v,6))
    def ball(self,x,y,z,w,h,d,col,**kw):self.part('Bead',x,y,z,w,h,d,col,kind=0,**kw)
    def disc(self,x,y,z,w,h,col,front=False,**kw):
        self.part('Round',x,y,z,h,w,w,col,(0,90,0)if front else(0,0,90),kind=2,**kw)
    def save(self):
        for k,x in enumerate(self.xml.iter('Item')):x.set('referent','F'+self.name+str(k))
        E.ElementTree(self.xml).write(CACHE/(self.name+'.rbxmx'),encoding='utf-8')
        print(self.name,len(self.xml.findall('.//Item')))
def label(s,word,x,y,z,w,h,color=cream,angle=0,letters=ink):
    s.part('Trim',x,y-.09,z-.14,w+.25,h+.2,.27,edge,(0,0,angle),mat=512)
    s.part('Letter|'+letters+'|'+word,x,y,z,w,h,.2,color,(0,0,angle))
    for sign in (-1,1):
        if w>6:
            s.part('Tape',x+sign*(w*.5-.46),y+h*.42+sign*w*.5*sin(deg(angle)),z+.15,1.62,.48,.06,'f8d593',(0,0,angle-28*sign))
        s.disc(x+sign*(w*.5-.2),y+sin(deg(angle))*sign*(w*.5-.2),z+.13,.115,.11,wood,True)
def pot(s,x,z,k=1):
    for y,h,w,c in [(.52,1,1.27,card),(1,.2,1.49,oak),(1.12,.06,1.28,edge)]:s.disc(x,y*k,z,w*k,h*k,c)
    for i in range(6):
        a=i*60
        s.ball(x+.44*k*sin(deg(a)),1.55*k,z+.44*k*cos(deg(a)),.48*k,(1.26+i%3*.21)*k,.34*k,[jade,lime,'4e9b3b'][i%3],angles=(30,a,0))
def pencil(s,x,y,z,h,r):
    for offset,height,col in [(h*.5,h,sun),(h+.16,.32,'d6d2c9'),(h+.43,.21,grey),(h+.85,.67,'f37964')]:
        s.disc(x,y+offset,z,r*2,height,col)
def sign(s,z,base,mode):
    s.module('Flight Club')
    s.origin=(0,base,z); p=s.part
    for k in [-1,1]:
        if mode=='Desk':pencil(s,k*12.1,0,0,16.8,.7)
        else:
            p('Post',k*12.1,7.5,0,.65,15,.74,wood,solid=True,mat=512)
            p('Brace',k*10.85,11.45,0,.36,4,.5,oak,(0,0,-k*39))
            p('Block',k*12.1,.6,0,1.6,1.2,1.5,red)
            p('Block',k*12.1,1.8,0,1.6,1.2,1.5,blue)
    for j in range(-14,15):
        y=13.55+.49*cos(j*.15)
        p('Rib',j*1.04,y+1.1,0,1.16,5.08+.14*sin(j*56),.62,card,(0,0,-j*.26),mat=512)
        p('Paper',j*1.04,y+1.1,.34,1.1,4.73+.11*sin(j*43),.24,cream,(0,0,-j*.27))
    for j,(letter,col) in enumerate(zip('FLIGHTCLUB',[red,blue,jade,'e9a113','8c45ae','ed6422',red,blue,'33914d','c72e64'])):
        x=(j-4.5)*2.41+(-.65 if j<6 else .62)
        p('Letter|'+col+'|'+letter,x,14.67+.5*cos(x*.155),.51,2.25,4.2,.1,cream,(0,0,[-3,2,-4,3][j%4]),alpha=1)
    for x in [-12.23,12.23]:
        p('Tape',x,15.82,.6,2.56,.72,.04,'edca85',(0,0,-26 if x>0 else 26))
        for j in range(4):
            p('String',x*.88+j*(1 if x>0 else -1),12.26-.2*(j%2),0,.81,.71,.22,[red,sun,jade,sky][j],(0,0,45))
def shop(s):
    s.module('Shop');s.origin=(-19,0,0);p=s.part
    p('Cabinet',0,4,0,17.7,8,6.4,edge,solid=True,mat=512)
    p('Lining',0,4.5,3.26,17.5,7.6,.22,navy)
    for x in [-8.7,8.7]:
        p('Pillar',x,4.35,4,.51,8.7,5.5,card,solid=True)
        p('Edge',x,4.35,6.77,.54,8.7,.1,oak)
        p('Casing',x*.955,4.35,4,.28,8.7,5.45,blue)
    p('Counter',0,1.21,5.36,17.9,2.42,3.8,blue,solid=True)
    p('Plinth',0,.32,5.44,18.1,.46,4,navy)
    p('Countertop',0,2.52,5.49,18.1,.37,4.07,oak,solid=True,mat=512)
    for i in range(60):p('Flute',-8.82+i*.299,2.51,7.543,.12,.16,.055,edge,(0,0,17))
    p('Signboard',0,8.55,1.53,18.2,2.61,8.73,blue)
    p('Ledge',0,9.92,1.54,18.4,.26,8.95,oak)
    for j in range(2):s.disc(0,10.64,4.32+j*.53,8.55-j*.48,1.22-j*.25,card if not j else navy,True)
    for k in range(13):
        x=(k-6)*1.43;c=red if k%2==0 else ivory
        p('Awning',x,8.16,6.28,1.44,.27,5.85,c,(20,0,0))
        p('Valance',x,6.87,9.0,1.433,.76,.24,c)
        s.disc(x,6.5,9.0,1.43,.23,c,True)
    label(s,'SHOP',0,9.89,6.17,9.25,2.55,cream,2)
    for y in range(3):p('Cart',0,12.19+y*.38,5.55,2.16+.27*y,.34,.29,sun)
    p('Handle',-1.4,12.87,5.55,.26,1.39,.3,sun,(0,0,22))
    p('Handle',-1.86,13.49,5.55,.8,.22,.3,sun)
    for x in [-.73,.73]:s.disc(x,11.54,5.55,.48,.28,sun,True)
    for x in [-5,4]:
        p('Shelf',x,4.45,3.91,6.5,.13,1.15,oak)
        for k in range(6):
            h=.83+.45*abs(sin(k*23));p('Stock',x-2.62+k*1.05,4.52+h/2,3.84,.78,h,.71,[jade,red,sun,wood,blue,oak][k])
    for x in [-5.6,0,5.6]:
        s.disc(x,6.65,6.5,1.32,.22,navy)
        s.disc(x,6.5,6.5,1.05,.11,'ffe18c',mat=288)
        if x:
            s.disc(x,2.9,5.78,3.5,.45,'e7a11e')
            s.disc(x,3.14,5.78,3.24,.1,'fff4ab',mat=288)
    # Blue-cap wooden shopkeeper
    p('Shirt',0,3.45,4.67,1.79,1.81,.92,sun)
    p('Overalls',0,3.14,5.17,1.84,1,.17,blue)
    s.ball(0,4.68,5.25,2.14,2.05,2.05,'ffd395')
    s.ball(0,5.33,5.24,2.36,1.12,2.29,blue)
    s.ball(0,5.17,5.96,2.16,.17,2.05,blue)
    for k in [-1,1]:
        p('Strap',k*.63,3.84,5.16,.28,.86,.22,blue)
        s.ball(k*1,3.30,5.86,.71,.81,.8,'ffd395')
        s.ball(k*.39,4.7,6.21,.14,.24,.12,ink)
    for j in range(-3,4):s.ball(j*.095,4.24+.018*j*j,6.19,.137,.112,.09,ink)
    for i in range(3):s.disc(-9.8,.44+i*.83,5.63,2,.8,[blue,sun,red][i])
    pot(s,9.68,6,1.13)
def duels(s):
    s.module('Duels');s.origin=(18.8,0,0);p=s.part
    for k in [-1,1]:
        p('Gantry',k*13.58,5.2,-6,.55,10.4,.65,oak,mat=512,solid=True)
        p('Crossbrace',k*12.1,8.64,-6,.37,4.21,.56,card,(0,0,-k*45))
        p('Flagpole',k*4.29,11.6,-6,.19,4.11,.23,oak,(0,0,-k*38))
        p('Banner',k*6.23,12,-6,2.25,1.4,.24,red if k==-1 else blue,(0,0,8*k))
    p('Header',0,10.35,-6,28,.67,1.91,oak,mat=512)
    label(s,'DUELS',0,10.75,-4.73,10,2.74,cream,-2)
    for side in (-1,1):
        x=side*6.9
        for count,z,d in [(1,-7.55,5.92),(2,4.8,10.98)]:
            p('Border',x,.12,z,11.95,.24,d+.57,oak,solid=True)
            for team in [-1,1]:
                c=red if team<0 else blue
                xx=x+team*2.83
                p('Mat',xx,.255,z,5.62,.095,d,c,solid=True)
                for j in range(count):
                    zz=z+(j-(count-1)*.5)*5.39
                    s.disc(xx,.31,zz,4.63,.052,ivory)
                    s.disc(xx,.345,zz,3.97,.04,c)
                p('Pennant',x+team*5.81,1.48,z-d/2,.12,2.96,.12,oak)
                p('Flag',x+team*5.32,2.42,z-d/2,1.1,.81,.12,c)
            y=3.5 if count==1 else 1.93
            p('Peg',x,y/2,z-d/2-.23,.23,y,.28,card)
            label(s,str(count)+'v'+str(count),x,y,z-d/2-.11,4.22,1.88,cream,side)
    for k in [-1,1]:pot(s,k*13.5,11.3,1.24)

def rail(s,x,y,z,length,axis=False):
    p=s.part
    steps=math.ceil(length/6)
    for i in range(steps+1):
        delta=(i/steps-.5)*length
        p('Post',x+(0 if axis else delta),y+1.55,z+(delta if axis else 0),.43,3.1,.43,card,mat=512,solid=True)
    for i in (1,2.69):
        p('Rail',x,y+i,z,length,.3,.31,sun,(0,90 if axis else 0,0),solid=True)
def wall(s,x,z,w,d):
    s.part('Walk limit',x,10,z,w,24,d,black,alpha=1,solid=True)
def bench(s,x,z):
    for q in [-1,1]:
        s.part('Bench legs',x+q*2,.72,z,.49,1.44,1.87,oak,mat=512)
        s.part('Bench back',x+q*2,1.86,z-.8,.36,3.25,.4,wood)
    for y in [1.57,2.26,3.04]:
        b=z if y<2 else z-.55
        for dx,l,c in [(0,5.77,sun),(3.03,.34,grey),(3.5,.62,'ed6865')]:
            s.part('Pencil seat',x+dx,y,b,l,.63,.63,c,kind=2)
def scope(s,x,z):
    p=s.part
    for i in range(3):
        t=120*i
        p('Tripod',x+.56*sin(deg(t)),1.38,z+.56*cos(deg(t)),.18,3,.18,wood,(-20,t,0))
    for d,l,r,c in [(0,3.1,.91,blue),(-1.47,.46,1.19,sun),(-1.766,.16,.91,navy),(1.8,.58,.6,sun)]:
        p('Scope',x,3.48-d*.26,z+d,l,r,r,c,(0,90,-14),kind=2)
    s.disc(x,2.98,z,.95,1.2,red)
def housetop(s,w,h,d,col):
    p=s.part
    for k in [-1,1]:
        p('Corner',k*(w/2-.26),h/2,0,.55,h,d,oak,solid=True,mat=512)
        p('Edge',k*(w/2-.26),h*.64,d*.51,.59,h*.72,.17,col)
        for j in range(3):
            p('Cap',k*(w/2-.26),.35+j*.61,d*.53,.71,.61,.42,[red,sun,blue][j])
    p('Back',0,h/2,-d*.5,w,h,.36,wood,solid=True,mat=512)
    p('Liner',0,h/2,-d*.5+.2,w-.98,h-.62,.14,navy)
    p('Floor',0,.12,0,w,.24,d,oak,solid=True,mat=512)
    p('Roof',0,h,0,w+.55,.65,d+1,col,solid=True)
    p('Lip',0,h-.18,(d+1)/2,w+.65,.26,.22,cream)
    for i in [-1,0,1]:
        p('Lamp',w*.32*i,h-.54,d*.31,1.55,.22,.43,'ffdf82',mat=288)
def tree(s,x,z,h):
    p=s.part
    p('Stem',x,h*.34,z,.6,h*.68,.62,wood,mat=512,solid=True)
    for side in [-1,1]:
        p('Branch',x+side*.72,h*.46,z,.35,h*.38,.3,oak,(0,0,-30*side),mat=512)
        s.ball(x+side*1.31,h*.67,z,3.44,h*.43,3.19,jade if side>0 else '87b338')
    s.ball(x,h*.82,z,4.1,h*.59,3.86,'a6c82c')
    s.disc(x,.31,z,4.54,.59,card)
    s.disc(x,.67,z,4.21,.23,'6ba32c')
    for j in range(3):
        s.ball(x+1.55*math.sin(2*j),.94,z+1.55*math.cos(2*j),.64,.64,.64,[ivory,sun,red][j])
def extras(s):
    p=s.part
    s.module('Hangar')
    s.origin=(-20,0,-29)
    housetop(s,15.5,8,7.5,blue)
    # Curved corrugated hood and inset stripes
    for j in range(19):
        a=(j-9)*.112
        for z,d,c in [(0,8,cream),(4.14,.6,red if j%2 else ivory)]:
            p('Arch',8.7*sin(a),4.1+8.7*cos(a),z,1.06,.51,d,c,(0,0,-math.degrees(a)))
    label(s,'HANGAR',0,9.56,4.64,11.5,2.58)
    for k in range(-2,3):
        p('Tool',k*2,4.97,-3.48,.66,3,.39,[red,sun,sky,jade,red][k+2],(0,0,k*8))
    for j in range(3):
        s.disc(0,.45+j*.36,.33,9.3-j*.44,.37,[navy,sky,'ffc758'][j])
    for x in [-6,6]:
        p('Caution stripe',x,1.44,4.42,.61,2.86,.52,sun,solid=True)
        p('Hazard',x,1.9,4.42,.65,.7,.54,black)
    s.module('Training')
    s.origin=(21,0,-29)
    housetop(s,15.5,9,7,teal)
    label(s,'TRAINING',0,9.23,3.98,12.7,2.55)
    for x in [-4.4,0,4.4]:
        y=4.74-.127*abs(x)
        p('Stand',x,y/2,0,.29,y,.29,oak)
        for j,c in enumerate([edge,ivory,red,ivory,red]):
            s.disc(x,y,.21+j*.17,3.92-.78*j,.18,c,True)
        for j in range(3):
            p('Ticket',x,1.02+j*.23,2.82,3.4,.22,1.2,[blue,sun,card][j])
    s.module('Rewards')
    s.origin=(-19.6,0,31.4)
    # Face back toward spawn. The circular lid is a stack of bent slats.
    for j in range(8):
        p('Plank',0,.46+j*.57,0,12,.55,6,oak if j%2 else 'dd9346',solid=True,mat=512)
    for k in [-5.15,5.15]:
        p('Band',k,2.28,0,.88,4.58,6.1,sun)
    for j in range(15):
        a=(j-7)*pi/15
        for x,w,c in [(0,12,card),(-5.15,.89,sun),(5.15,.89,sun)]:
            rr=3 if x==0 else 3.17
            p('Curved lid',x,4.65+rr*cos(a),rr*sin(a),w,.4,.708,c,(j*12-84,0,0),solid=True)
    for side in [-1,1]:
        p('Lid side',side*5.9,4.59,0,.35,5.81,5.81,oak,kind=2)
        p('Buckle',0,4.39,side*3.24,2.45,2.13,.33,sun)
        s.disc(0,4.6,side*3.455,.64,.14,ink,True)
        p('Keyhole',0,4.13,side*3.455,.35,.57,.11,ink)
    backlabel(s,'REWARDS',0,8.83,-1,11,2.52)
    for x in [-4,4]:p('Sign leg',x,7.92,0,.35,3.84,.32,wood)
    for side in [-1,1]:
        x=side*7.55
        p('Parcel',x,1.33,-.9,2.63,2.63,2.55,red if side==1 else blue,solid=True)
        p('Ribbon',x,1.33,-.9,.49,2.71,2.67,sun)
        p('Ribbon',x,1.33,-.9,2.67,.5,2.65,sun)
        for j in [-1,1]:
            s.ball(x+j*.38,2.9,-.91,.49,1.07,.52,sun,angles=(0,0,-47*j))
    s.module('Missions')
    s.origin=(20,0,31)
    for x in [-6.55,6.55]:p('Easel',x,4.27,0,.7,8.54,1,wood,solid=True,mat=512)
    p('Frame',0,5.61,0,15.9,8.31,.52,wood,solid=True,mat=512)
    p('Cork',0,5.61,-.34,15.33,7.79,.26,'ce8e51',mat=512)
    backlabel(s,'MISSIONS',0,9.24,-.56,11,2.25)
    for j,(x,word) in enumerate([(-4.87,'Fly'),(0,'Fold'),(4.87,'Win')]):
        p('Paper',x,5,-.57,4.18,4.99,.16,[ivory,'ffe57c','aae7ff'][j],(0,0,x*.67))
        backlabel(s,word,x,5.36,-.69,3.45,1.63,False)
        s.disc(x,7.15,-.79,.4,.18,[red,blue,red][j],True)
        for k in range(2):p('Line',x,3.6+.43*k,-.707,2.56-.24*k,.065,.04,navy)
    s.module('Promenade')
    for side in [-1,1]:
        for x,z,h in [(31,14,9.3),(30.6,-17.6,11.9),(29,-27,8.1),(28,24,8.5)]:
            tree(s,x*side,z,h)
        for z in ([] if s.name=='Bell' else [-20,-14,14,21]):
            p('Kerb',side*7.6,.145,z,1,.28,4.5,ivory)
        for j in range(3):
            p('Pedestrian',side*(9+j*1.68),.08,-13.5,1.07,.11,3,cream)
        for j in range(4):
            p('Station light',side*6.54,.13,2-j*6,.37,.25,1.8,'ffdf99',mat=288)
    # Thread and folded pennants above the back row
    for k in [-1,1]:pencil(s,28*k,0,21,13,.39)
    for j in range(25):
        x=(j-12)*2.32;y=11.3+2.03*(x/28)**2
        p('Thread',x,y,21,2.39,.085,.08,wood,(0,0,x*.31))
        if abs(x)>7:p('Pennant',x,y-.72,21,.96,.96,.12,[red,blue,jade,sun][j%4],(0,0,45))
def backlabel(s,word,x,y,z,w,h,frame=True):
    if frame:s.part('Sign rim',x,y,z,w+.4,h+.33,.32,edge)
    s.part('Back|2d1c18|'+word,x,y,z-.19,w,h,.14,cream,alpha=0 if frame else 1)

def detail(s):
    # Specific shop details sit on the countertop or the shelf.
    p=s.part
    s.module('Stock')
    s.origin=(-19,0,0)
    for side in [-1,1]:
        for z in [-1.95,1.6]:
            p('Side stripe',side*8.9,4.5,z,.18,7.8,.33,oak)
        for i in range(3):
            p('Washi',side*(7.33-i*.89),5.19,4.45,.8,.26,.8,[sun,red,sky][i],(0,90,0),kind=2)
            s.disc(side*(7.33-i*.89),5.19,4.61,.4,.13,cream,True)
        for j in range(3):
            p('Corner',side*8.53,1.85-j*.66,7.34,.73,.41,.2,[sun,'e79c2a',sun][j])
        for j in range(2):
            s.disc(side*8.39,.49+j*1.63,7.46,.16,.13,navy,True)
        p('Window light',side*5.6,6.61,5.67,3.78,.12,.45,'ffdd85',mat=288)
        # Small illuminated display steps.
        for j in range(3):s.disc(side*5.6,2.74+j*.16,5.78,4.46-j*.21,.15,[navy,'df902c','ffca39'][j])
        label(s,'Dragon' if side>0 else 'Crane',side*5.58,1.44,7.47,4.85,1.38,cream,-side*2)
    for k in (-1,1):
        s.ball(k*.63,4.56,6.04,.26,.14,.16,'f0986b')
        p('Coverall',k*.64,3.57,5.5,.32,.95,.23,blue)
        s.disc(k*.64,3.66,5.68,.19,.08,sun,True)
    s.disc(0,5.48,6.35,.47,.07,cream,True)
    s.disc(0,5.48,6.4,.23,.07,red,True)
    p('Stamp|star',0,1.38,7.56,1.85,1.85,.04,sun,alpha=1)
    s.module('Court trim')
    s.origin=(18.8,0,0)
    for groupx in (-6.9,6.9):
        for z,d in [(-7.55,5.92),(4.8,10.98)]:
            for side in [-1,1]:
                x=groupx+side*5.9
                p('Side binding',x,.32,z,.24,.24,d+.35,wood)
                for dz in [-1,1]:
                    s.disc(x,.5,z+dz*d*.49,.26,.19,'ffe795')
                p('Team end',groupx+side*2.82,.37,z+d/2+.16,5.58,.17,.27,sky if side>0 else 'ff9270')
    for side in (-1,1):
        p('Tie',side*13.53,7.4,-6,.67,.39,.72,red if side<0 else blue)
        for j in range(4):s.disc(side*13.54,5.42+j*.39,-5.64,.14,.1,sun,True)
        p('Support',side*13.5,1.1,-6,1.36,2.2,1.36,card)
        p('Side rail',side*13.55,1.95,0,.25,.32,18,oak)
        for j in range(4):p('Side post',side*13.55,1.19,-9+j*6,.33,2.38,.32,wood)
        for i in range(4):
            p('Flags',side*(11.8-i*1.59),9.5,-5.01,.78,.78,.17,[red,cream,sun,blue][i],(0,0,45))
    s.module('Victory star')
    s.origin=(-19.6,0,31.4)
    for side in [-1,1]:
        p('Chest corners',side*5.15,1.19,-3.15,.72,1.72,.25,sun)
        for j in range(2):
            s.disc(side*5.17,.96+j*2.33,-3.24,.32,.07,wood,True)
    p('Stamp|star',0,2.39,-3.61,3.77,3.77,.04,sun,alpha=1)
    for dx in [-1,1]:p('Tie',dx*.52,1.69,-3.45,1.12,2.63,.08,blue,(0,0,dx*20))
    s.module('Practice gate')
    s.origin=(21,0,-29)
    for j in range(18):
        a=j*pi/9
        p('Practice ring',2.11*sin(a),4.7+2.11*cos(a),3.27,.77,.22,.29,[red,blue,sun,jade,cream,blue][j%6],(0,0,-20*j))
    # The dark desk apron is the walking path. Keep the central lane clear.

def plaza(s):
    # Pilot units. Local +Z is each building's entrance. The two decks straddle
    # the actual tunnel, whose center is at world X=0. No changes to the map.
    p=s.part
    s.module('Chamber')
    s.disc(0,-.44,0,157,.84,'bf945c',solid=True)
    for r,c in [(40,navy),(39,cream),(37,'c88e53'),(35,'e6bb79')]:
        s.disc(0,.003+(40-r)*.007,0,r,.016,c)
    for j in range(64):
        a=deg(j*360/64)
        p('Walk limit',77*sin(a),6,77*cos(a),8,12,.6,navy,(0,j*360/64,0),alpha=1,solid=True) if abs(sin(a))>.245 else None
        if j%2==0 and abs(sin(a))>.27:
            p('Rib',69*sin(a),26,69*cos(a),1,54,1.2,oak,(-17,j*360/64,0),mat=512)
            s.ball(63*sin(a),26,63*cos(a),1.6,1.6,1.6,'ffe197',mat=288)
    def turn(name,x,z,a):
        s.module(name)
        s.origin=(x,0,z)
        s.yaw=a
    def reset():
        s.yaw=0
    def seat(x,z):
        for i in [-1,1]:
            p('Support',x+i*3.5,.82,z,.44,1.65,2.5,navy,solid=True)
            p('Post',x+i*3.5,2,z-1,.44,3.9,.45,navy,solid=True)
        for i in range(3):
            p('Plank',x,1.64,z-.75+i*.75,9,.25,.69,oak,solid=True)
        for y in [2.7,3.54]:p('Plank',x,y,z-1.16,9,.68,.25,wood,solid=True)
        for i in [-1,1]:p('Sit',x+2.25*i,1.77,z,3.9,.14,1.95,navy,solid=True,alpha=1)
    for side in [-1,1]:
        turn('North deck' if side==-1 else 'South deck',0,0,0 if side==-1 else 180)
        p('Walk',0,-.45,-93,37.5,.84,43,'e8bd77',solid=True)
        p('Deck edge',0,-2,-102,65,3.76,30,edge,solid=True)
        p('Walk',0,-.08,-102,64,.1,29,'e8bd77',solid=True)
        for k in (-1,1):
            p('Edge',k*18.9,2,-81,.5,5,14,oak,solid=True)
            for x,z,w,d in [(32*k,-102,.5,30),(k*25,-87.6,14,.5),(k*16,-116,32,.5)]:
                p('Rail',x,3.1,z,w,.46,d,navy)
                p('Rail',x,1.5,z,w,.22,d,wood)
                p('Walk limit',x,5,z,w,10,d,navy,solid=True,alpha=1)
                for t in range(5):
                    p('Post',x+(t-2)*w*.25,1.7,z+(t-2)*d*.25,.6,3.4,.6,oak)
            seat(21*k,-92)
        scope(s,8,-111)
        for k in (-1,1):
            p('Post',k*15,9,-65,1.5,18,1.5,navy,solid=True)
            for j,c in enumerate([red,sun,teal]):p('Band',k*15,1+1.5*j,-65,2,1.45,2,c)
        p('Header',0,17,-65,35,5.6,1.15,navy)
        label(s,'FLIGHT CLUB',0,17,-64.32,33,4.7,cream,0,navy)
        reset()
    # Six independent shopfronts. All face the origin.
    for name,x,z,a,w,d,c in [
        ('Shop',-38,36,134,38,23,red),('Duels',38,36,-134,40,33,blue),
        ('Hangar',-55,0,90,32,21,teal),('Rewards',55,0,-90,32,21,'b84935'),
        ('Training',-36,-39,43,34,21,blue),('Missions',36,-39,-43,34,21,jade)]:
        turn(name,x,z,a)
        front=d/2
        duel=name=='Duels'
        p('Border',0,.064,0,w,.17,d,edge,solid=True)
        p('Mat',0,.17,0,w-.5,.065,d-.5,'f6d59f',solid=True)
        for side in [-1,1]:
            for j in [-1,1]:
                p('Pillar',side*(w/2-.45),7.1,j*(front-.55),.88,14,.88,oak,solid=True)
                p('Band',side*(w/2-.45),1.34,j*(front-.55),1.15,2.35,1.12,c)
        p('Wall',0,6.2,-front+.2,w-.5,12,.52,c if not duel else navy,solid=True)
        p('Header',0,13.7,front-.6,w+1,2.3,1.52,c)
        label(s,name.upper(),0,14.62,front+.47,17 if not duel else 18,4.3,cream,0,ink)
        if not duel:
            p('Roof',0,13.35,0,w+1,.62,d+1,c,solid=True)
            for j in range(11):
                p('Awning',(j-5)*w/11,12.08,front+.5,w/11,.38,3.5,c if j%2==0 else cream,(14,0,0))
        if duel:
            for k in [-1,1]:
                for count,t in [(1,-10.15),(2,5.5)]:
                    cx=k*9.55
                    depth=9 if count==1 else 17.5
                    p('Border',cx,.3,t,18,.17,depth,navy,solid=True)
                    for side in [-1,1]:
                        xx=cx+side*4.35
                        shade=red if side<0 else blue
                        p('Mat',xx,.42,t,8.58,.12,depth-.5,shade,solid=True)
                        for h in range(count):
                            zz=t+(h-(count-1)*.5)*8.38
                            s.disc(xx,.504,zz,7.65,.04,ivory)
                            s.disc(xx,.544,zz,6.67,.04,shade)
                    p('Peg',cx,2.2,t-depth/2,.34,4.4,.36,oak)
                    label(s,str(count)+'v'+str(count),cx,4.4,t-depth/2+.22,5,2.28,cream)
            label(s,'1v1',0,9,-front+.7,8,3,cream)
            for side in [-1,1]:p('Flag',side*11,9,-front+.58,11,3,.13,red if side<0 else blue)
        if name=='Shop':
            p('Counter',0,2,-5,20,3.65,3.3,navy,solid=True)
            for side in [-1,1]:
                x1=side*10
                s.disc(x1,1.4,4,9,2.4,navy,solid=True)
                s.disc(x1,2.7,4,8.8,.27,sun)
                s.disc(x1,2.9,4,7.9,.14,cream,mat=288)
                for j in range(3):
                    p('Shelf',side*11,4+2.65*j,-10,12,.28,2,oak)
                    for h in range(4):p('Stock',side*11-4.1+2.78*h,5+j*2.65,-10,2.29,1.77,1.84,[sun,navy,jade,cream][(h+j)%4])
            label(s,'Shop',0,8.4,-10.7,8,3.8,cream)
        elif name=='Hangar':
            s.disc(0,1.13,0,17,1.8,navy,solid=True)
            s.disc(0,2.11,0,16,.16,sun)
            for q in [-1,1]:
                p('Cabinet',q*12,3,-7,5,5.7,4,red,solid=True)
                for j in range(4):p('Band',q*12,1+j*1.3,-4.9,4.2,.4,.22,cream)
        elif name=='Rewards':
            for q in [-1,1,0]:
                y=1 if q else 1.35
                p('Cabinet',q*9.8,2.65*y,-1,7*y,5*y,6*y,sun if not q else blue,solid=True)
                p('Curved lid',q*9.8,5*y,-1,7*y,6*y,6*y,red if not q else sky,kind=2)
                p('Band',q*9.8,4*y,-1,1.6*y,2*y,6.2*y,oak)
        elif name=='Training':
            for q in [-1,0,1]:
                for j in range(4):s.disc(9*q,6.9,-6+j*.21,7.65-1.95*j,.32,red if j%2==0 else cream,True)
            p('Counter',0,2,4,26,3.6,3,oak,solid=True)
        elif name=='Missions':
            p('Cork',0,6.1,-5,28,11.4,1,card,solid=True)
            for q in [-1,0,1]:
                label(s,['Daily','Weekly','Goals'][q+1],q*8.8,9.4,-4.17,8,2.7,cream)
                for j in range(2):p('Paper',q*8.8,3+j*3,-4.2,6.9,2.53,.15,ivory,(0,0,q*3-j*4))
        reset()
    for k in [-1,1]:
        for j in [-1,1]:
            turn('Seating',k*20,j*12,-120*k if j>0 else -60*k)
            seat(0,0)
            reset()
    turn('Pilot station',-22,57,0)
    p('Seat',0,1.7,0,3.1,.54,3,blue,solid=True)
    p('Console',0,2.47,-2.2,5.7,.38,1.7,oak,solid=True)
    p('Chair support',0,.85,0,.7,1.7,.7,navy)
    s.save()

def make(which):
    s=Scene(which);p=s.part
    # One pilot unit = two studs. No movement of the surrounding map.
    if which=='Volcano':return plaza(s)
    desk=which=='Desk'
    far= -36 if desk else -43
    back=37 if desk else 52
    w=34
    p('Walk',0,-.37,(back+far)*.5,2*w,.66,back-far,'dab16b',alpha=0 if desk else 1,solid=True)
    wall(s,0,back,2*w,1)
    for side in (-1,1):wall(s,w*side,(far+back)*.5,1,back-far)
    if desk:
        # Thin playmat on the desk sits above both existing runway light rows.
        for x in [-17.7,18.5]:
            p('Craft mat',x,-.016,.3,24,.048,22,'c7d888')
        for x in [-28,28]:
            for i in range(3):
                p('Tape',x,.025,16+i*1.3,7,.052,.75,['eee4c6','d79050','d3e4ad'][i])
    if not desk:
        for side in [-1,1]:
            p('Station apron',side*19,-.006,0,26.5,.075,22.3,'f6e4b8',solid=True)
            for z in [-42,42]:
                wall(s,side*42,z,21,21)
    else:
        for side in [-1,1]:
            p('Lane',side*6,.034,(far+back)*.5,.17,.06,back-far,ivory)
        for z in range(far+2,back-1,4):p('Dash',0,.039,z,.44,.043,2,sun)
    for x in ([] if which=='Bell' else [-5,-3,-1,1,3,5]):p('Crosswalk',x,.062,10.5,1.04,.058,2.8,ivory)
    shop(s);duels(s);extras(s);detail(s)
    s.module('Lookout')
    if not desk:
        wall(s,0,far,w*2,1)
    else:
        rail(s,0,0,far+1,w*2)
        wall(s,0,far,w*2,1)
    if desk:
        for x in [-18,18]:rail(s,32*(1 if x>0 else -1),0,-18,28,True)
    scope(s,7,far+4)
    bench(s,-16,-16.3);bench(s,17,-16.3)
    for x in [-10,10]:
        pot(s,x,-13,1.1);pot(s,x,12.8,.88)
    sign(s,-20,0,which)
    s.module('Pilot station')
    # Autopilot demonstration seat is outside the walking lane.
    p('Seat',-28,1.7,20,3.1,.54,3,blue,solid=True)
    p('Seat back',-28,3.2,21.3,3.1,3.5,.32,sky,solid=True)
    p('Chair support',-28,.85,20,.58,1.75,.58,grey,kind=2,angles=(0,0,90))
    s.disc(-28,.22,20,3.3,.26,navy)
    p('Console',-28,2.47,17.8,5.7,.36,1.7,oak,solid=True)
    for i in [-1,1]:p('Console leg',-28+i*2.5,1.2,17.8,.3,2.4,1.4,wood,solid=True)
    trim(s)
    s.save()
def trim(s):
    p=s.part
    s.module('Apron details')
    for i in [-1,1]:
        # Hangar and practice buildings have working backs facing the spectator route.
        x=-20 if i<0 else 21
        z=-33.16 if i<0 else -32.96
        p('Window frame',x,4.6,z,12.78,4.51,.26,oak)
        for j in range(4):
            p('Window',x+(j-1.5)*3.07,4.6,z-.21,2.79,3.92,.18,'26648c')
            for a in range(2):
                p('Reflection',x+(j-1.5)*3.07-.51+a*.47,4.6,z-.32,.18,2.6-a*.37,.075,'87d2ed',(0,0,27))
        p('Sill',x,2.31,z-.23,13.4,.32,.88,card)
        backlabel(s,'Hangar' if i<0 else 'Training',x,7.86,z-.15,8.91,1.9)
        for side in [-1,1]:
            p('End tie',x+side*7.55,3.9,z,.56,7.8,.55,wood)
            for j in range(3):
                p('Porthole',x+side*7.8,5.8,-31.3+2.1*j,.2,2.47,1.75,navy)
                p('Porthole',x+side*7.92,5.8,-31.3+2.1*j,.12,2.22,1.54,sky)
    # A second face on the arch for pilots walking back into town.
    z=-20
    backlabel(s,'FLIGHT CLUB',0,15,z-.72,21,3.15)
    for side in [-1,1]:
        for j in range(5):
            p('Diagonal',side*12.07,2.7+j*.76,z+.37,.92,.39,.19,[red,cream][j%2],(0,0,-22))
    # Pilot station controls, gauges and writing pad
    for k in range(3):
        p('Console panel',-28+(k-1)*1.64,2.96,17.4,1.52,.96,.26,navy,(-14,0,0))
        p('Console glass',-28+(k-1)*1.64,2.97,17.58,1.21,.61,.09,[sky,jade,sun][k],(-14,0,0))
    p('Notebook',-28.3,2.73,18.07,2.6,.13,.76,cream)
    for j in range(3):s.disc(-26.55+.5*j,2.8,18.08,.39,.22,[jade,red,sun][j])
    label(s,'Pilot desk',-28,1.82,18.69,4.7,1.23,ivory)
    if s.name=='Desk':
        # Side-on landing stripes give each approach a clear threshold.
        for side in [-1,1]:
            for i in range(4):
                p('Approach',side*(9.5+i*1.1),.062,-31,.55,.07,5.88,ivory)
    if s.name=='Bell':
        for side in [-1,1]:
            for z1 in [-8,5]:
                x=side*33
                s.disc(x,.42,z1,1.45,.76,navy)
                p('Lamppost',x,5,z1,.41,9.51,.42,teal)
                p('Lamp cap',x,10.18,z1,1.61,.32,1.6,teal)
                p('Lamp glass',x,9.32,z1,1.21,1.46,1.21,'ffec9c',mat=288)

if __name__=='__main__':
    for k in ['Desk','Bell','Volcano']:make(k)
