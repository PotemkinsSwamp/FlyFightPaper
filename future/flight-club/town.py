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
    def part(self,name,x,y,z,w,h,d,col,angles=V,kind=1,mat=272,solid=False,alpha=0,axes=None):
        assert min(w,h,d)>0
        ps=group(name,self.parent,'Seat' if name=='Sit' else ('WedgePart' if axes else 'Part')).find('Properties')
        for k,yes in [('Anchored',True),('CanCollide',solid),('CanTouch',name=='Sit'),('CanQuery',solid),('CastShadow',alpha==0)]:
            prop(ps,'bool',k,str(yes).lower())
        if name!='Sit' and not axes:prop(ps,'token','shape',kind)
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
        matrix=mul(rotation(0,self.yaw,0),axes) if axes else rotation(*angles)
        for k,v in enumerate(matrix):E.SubElement(cf,'R%d%d'%(k//3,k%3)).text=str(round(v,6))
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
def make(which):
    from club_chamber import plaza
    plaza(Scene(which))


if __name__=='__main__':
    for k in ('Desk','Bell','Volcano'):
        make(k)
