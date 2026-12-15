"""Concept D. Bake the pond giant as grouped native parts in the isolated trial."""
import math
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'science-lab'))
from parts import Parts, basis, yaw, I, item, prop

V=np.asarray
UP=V([0.,1.,0.])
Z=V([0.,0.,1.])
ICE_Y=.82
AT=V([-533., ICE_Y, -511.])
TURN=yaw(math.radians(28))
SNOW='F3F7FF'
CREAM='FFF0CD'
INK='251F31'
RED='C91A27'
FOAM='E62A35'
# The place overrides Fabric with a dark woven texture. Use the native fine
# grain for the red foam and yarn so the mittens stay visible in the shade.
KNIT=1328
WOOD=512
PACKED=1328
METAL=1088
HEAD=V([6.,115.,2.])
FACE=yaw(math.radians(24))


def roll(angle):
    c,s=math.cos(math.radians(angle)),math.sin(math.radians(angle))
    return V([[c,-s,0],[s,c,0],[0,0,1]])


def unit(v):
    return v/np.linalg.norm(v)


class Giant(Parts):
    def __init__(self,world):
        super().__init__(world)
        self.arena.find('Properties/string').text='PondGiant'
        self.boxes=[]

    def part(self,name,pos,size,color,rot=I,shape=1,alpha=0,solid=False,material=272):
        p,d=V(pos),V(size)*.5
        w=TURN@rot
        oval=shape==0 and np.ptp(size)>.001
        obj=super().part(name,AT+TURN@p,size,color,w,1 if oval else shape,alpha,False,material)
        if oval:
            # Roblox Ball renders the smallest diameter equally on all axes.
            # Its built-in sphere mesh on a block respects each measured axis.
            mesh=item(obj,'SpecialMesh','Packed oval')
            prop(mesh.find('Properties'),'token','MeshType',3)
            prop(mesh.find('Properties'),'Vector3','Scale',(1,1,1))
        if name in ('Head','Base','Middle'):
            offset=(6,18 if name=='Middle' else 32,60 if name=='Base' else 46)
            source=item(obj,'Attachment','Snow bounce')
            prop(source.find('Properties'),'CoordinateFrame','CFrame',list(w.T@offset)+list(I.ravel()))
            light=item(source,'PointLight','Reflected light').find('Properties')
            prop(light,'float','Brightness',1.18 if name!='Head' else 1.42)
            prop(light,'float','Range',60)
            rgb=ET.SubElement(light,'Color3',name='Color')
            for channel,value in zip('RGB',(1,.933,.827)):
                ET.SubElement(rgb,channel).text=str(value)
        props=obj.find('Properties')
        props.find('bool[@name="CastShadow"]').text='true'
        # Axis support of an ellipsoid, cylinder or box for the fit checks.
        projected=w*d
        if shape==0:extent=np.linalg.norm(projected,axis=1)
        elif shape==2:extent=abs(projected[:,0])+np.linalg.norm(projected[:,1:],axis=1)
        else:extent=abs(projected).sum(axis=1)
        center=AT+TURN@p
        self.boxes.append((name,center-extent,center+extent))
        return obj

    def oval(self,n,p,d,c=SNOW,rot=I,mat=PACKED):
        self.part(n,p,d,c,rot,0,material=mat)

    def disk(self,n,p,axis,r,depth,c,mat=272):
        self.part(n,p,(depth,2*r,2*r),c,basis(axis),2,material=mat)

    def tube(self,n,a,b,r,c,mat=272):
        self.beam(n,a,b,2*r,2*r,c,round=True,material=mat)

    def sweep(self,n,path,r,c,mat=272):
        for a,b in zip(path,path[1:]):
            u=unit(b-a)*r*.22
            self.tube(n,a-u,b+u,r,c,mat)

    def body(self):
        self.group('01 Packed snow')
        self.oval('Base',(0,27,0),(107,66,92))
        self.oval('Middle',(2,65,0),(77,50,72),rot=roll(6))
        self.oval('Head',HEAD,(79,68,74),rot=FACE)
        # Small scallops blend the foot into the frozen surface.
        for j in range(17):
            t=j*math.tau/17
            self.oval('Loose snow',((30+2*math.sin(5*t))*math.cos(t),.26,25.5*math.sin(t)),
                      (15+4*math.cos(5*t),3.2+1.8*math.sin(4*t),12.5),rot=yaw(-t))

    def face(self):
        self.group('02 Expression')
        frame=FACE@roll(10)
        def skin(x,y):
            z=37*math.sqrt(1-(x/39.5)**2-(y/34)**2)
            normal=unit(frame@V([x/39.5**2,y/34**2,z/37**2]))
            return HEAD+frame@V([x,y,z]),normal
        for s,lid,rim in [(-1,'006AD9','0845AE'),(1,'FFCA18','DB8208')]:
            p,n=skin(16*s,4.7)
            n=unit(n+.29*(frame@Z))
            self.disk('Lid edge',p+n*.35,n,8.3,2.6,rim)
            self.disk('Lid',p+n*1.55,n,7.94,1.06,lid)
            self.disk('Stamped ring',p+n*2.10,n,7.08,.16,rim)
            self.disk('Inset',p+n*2.19,n,6.65,.19,lid)
            self.disk('Pupil',p+n*2.7,n,1.86,1.1,INK)
            self.oval('Pupil dome',p+n*3.1,(1.15,3.54,3.54),INK,basis(n),272)
            self.oval('Catchlight',p+n*3.68+V([-.48,.58,0]),(.46,.46,.46),'EEF7FF',mat=272)
            p,n=skin(14*s,15.1)
            across=unit(np.cross(frame@UP,n))
            orient=np.column_stack((across,np.cross(n,across),n))@roll(24*s)
            self.part('Paper brow',p+n*.28,(16.4 if s<0 else 12.5,3.8,2.6),INK,orient)
        # Sweep the little grin over the cheek instead of bridging the curve.
        for j in range(16):
            def mouth(t):
                p,n=skin(12*t,-19+5.6*t*t-1.4*t)
                return p+n*.06
            t=-1+j/8
            a,b=mouth(t),mouth(t+.125)
            radius=.26+.62*(1-(t+.0625)**2)
            self.tube('Crooked smile',a-.09*(b-a),b+.09*(b-a),radius,'423045')

    def cone(self):
        self.group('03 Gym cone')
        plate=FACE@roll(9)
        base=HEAD+plate@V([.5,-5.,36.45])
        self.part('Orange flange',base,(16.6,17.6,2.7),'E85A0F',plate)
        for x in [-6.8,6.8]:
            for y in [-7.3,7.3]:
                self.disk('Moulded stud',base+plate@V([x,y,1.46]),plate@Z,.8,.48,'F68423')
        # Nose turns farther toward the viewer's right than the head does.
        n=unit(yaw(math.radians(55))@V([0,.146,1]))
        self.disk('Cone socket',base+n*1.2,n,6.65,3.5,'CC450C')
        # Tapered tangent panels keep the stripe wrapped around the cone.
        for a,b,c in [(1.5,15,'FF6810'),(15,21.4,'FFF8E6'),(21.4,36.6,'FF7116')]:
            self.taper('Cone stripe' if a==15 else 'Orange shell',base,n,a,b,6.59-.128*a,6.59-.128*b,c,20,.41)
        self.disk('Nose rim',base+n*36.65,n,2.02,1.15,'E8570E')
        self.disk('Open tip',base+n*37.27,n,.99,.16,'873013')

    def taper(self,key,origin,normal,a,b,r0,r1,col,count,thick):
        axis=basis(normal)
        mid=(a+b)/2
        dr=r1-r0
        for i in range(count):
            phi=i*math.tau/count
            radial=axis@V([0,math.cos(phi),math.sin(phi)])
            tangent=np.cross(normal,radial)
            length=unit(normal*(b-a)+radial*dr)
            outward=np.cross(tangent,length)
            self.part(key,origin+normal*mid+radial*((r0+r1-thick)*.5),
                      (math.hypot(b-a,dr)+.10,thick,2*max(r0,r1)*math.tan(math.pi/count)+.08),
                      col,np.column_stack((length,outward,tangent)))

    def bucket(self):
        self.group('04 Bucket')
        hat=yaw(math.radians(4))@roll(22)
        center=V([1.,133.,1.])
        n=hat@UP
        def point(x,y,z):
            return center+hat@V([x,y,z])
        def radius(h):return 37-9.5*h/37.5
        self.disk('Rolled brim',center,n,38.5,3.2,'0754C4')
        self.disk('Inside lip',center-n*1.48,n,37.65,.62,'132D74')
        for a,b,col in [(1.4,3.2,'124EB0'),(3.2,12,'FFF2DA'),(12,37.5,'064FC8')]:
            self.taper('Pail' if a!=3.2 else 'White band',center,n,a,b,radius(a),radius(b),col,48,1.1)
        self.disk('Bottom of bucket',center+n*37.5,n,27.62,1.5,'134DAE')
        self.oval('Snow cap',center+n*38.4,(54.3,6,54.3),rot=hat)
        for i in range(14):
            a=i*math.tau/14
            self.oval('Snow on edge',point(23.5*math.cos(a),38.1,23.5*math.sin(a)),
                      (8.5,3.2+1.6*math.cos(5*a),9.1),rot=hat)
        for s in [-1,1]:
            self.disk('Handle pivot',point(s*31.5,21,0),hat[:,0],2.68,4,'113684')
            self.disk('Cap nut',point(s*33.7,21,0),hat[:,0],1.95,.8,'92919D',METAL)
        path=[]
        for angle in np.linspace(0,math.pi,25):
            x=34.5*math.cos(angle)
            y=21+5*math.sin(angle)
            z=33.85*math.sin(angle)
            path.append(point(x,y,z))
        self.sweep('Wire bail',path,1.02,'B6B0A9',METAL)
        self.tube('Carry grip',point(-15,26,33),point(15,26,33),2.85,'FFF5DD')

    def scarf(self):
        self.group('05 Scarf')
        lean=roll(-6)
        # Rounded knit rolls join around the neck. Offset the folds at the front.
        for j in range(4):
            y=75.8+4.25*j
            self.oval('Knit fold',(4,y,1),(73.5-abs(2-j),13,73.5),['A51527','BE1024','D01B29','D81F2D'][j],lean,KNIT)
        # The tails are gently bent strips with a rolled hem on both edges.
        for j,knots in enumerate([
            [(-9,82,30),(-22,72,28),(-41,66,19),(-63,70,13),(-85,60,14)],
            [(-2,80,30),(-20,62,35),(-40,57,32),(-59,52,22),(-71,37,17)]
        ]):
            k=V([knots[0],*knots,knots[-1]])
            def at(i,t):
                a,b,c,d=k[i:i+4]
                return .5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3)
            path=[at(i,t) for i in range(4) for t in (0,.25,.5,.75)]+[V(knots[-1])]
            left,right=[],[]
            for i,p in enumerate(path):
                axis=unit(path[min(i+1,len(path)-1)]-path[max(i-1,0)])
                tangent=unit(np.cross(axis,Z))
                left.append(p+tangent*8)
                right.append(p-tangent*8)
            for i in range(len(path)-1):
                a,b=path[i:i+2]
                x=unit(b-a)
                y=unit(np.cross(x,Z))
                self.part('Scarf tail',(a+b)/2,(np.linalg.norm(b-a)+1.8,16.25,3.7),
                          'D22230' if j else 'AC1525',np.column_stack((x,y,np.cross(x,y))),material=KNIT)
            for edge in [left,right]:
                self.sweep('Soft hem',edge,1.33,'D11E2C' if j else 'BD1928',KNIT)

    def arm(self,left):
        self.group('06 Raised yardstick' if left else '07 Low yardstick')
        start=V([-16.,68.,8.] if left else [21.,77.,5.])
        end=V([-60.,104.,11.] if left else [75.,60.,5.])
        a=unit(end-start)
        b=unit(np.cross(Z,a))*(-1 if left else 1)
        width=12
        self.part('Wood ruler',(start+end)*.5,(np.linalg.norm(end-start)+2,width,3.6),'E8AE60',
                  basis(a,b),material=WOOD)
        for j,d in enumerate(np.arange(6,np.linalg.norm(end-start)-2,1.43)):
            length=(4.7 if j%5==0 else 2.8 if j%2==0 else 2.15)
            p=end-a*d+b*(width*.5-.4-length*.5)
            self.part('Ruler tick',p+Z*1.85,(.31,length,.22),'38211B',basis(a,b))
        self.group('08 High mitten' if left else '09 Low mitten')
        orient=yaw(math.radians(5 if left else -8))@roll(30 if left else -109)
        scale=1 if left else .84
        def local(x,y,z):return end+orient@V([x*scale,y*scale,z*scale])
        # A cream backing around die-cut red foam. The thumb is a second,
        # tilted lobe on the inner side of the palm.
        for z in (0,3.35,-3.35):
            col='FFEAC7' if z==0 else FOAM
            edge=1.65 if z==0 else 0
            depth=5.6 if z==0 else 2.7
            r=16.7+edge
            self.disk('Palm',local(0,30,z),orient@Z,r*scale,depth*scale,col,KNIT)
            self.part('Palm heel',local(0,19,z),V([2*r,22,depth-.14])*scale,col,orient,material=KNIT)
            self.disk('Heel',local(0,11,z),orient@Z,(12+edge)*scale,(depth+.15)*scale,col,KNIT)
            sign=1 if left else -1
            self.oval('Thumb',local(sign*19,17,z),V([18+2*edge,32+2*edge,depth])*scale,col,orient@roll(-37*sign),KNIT)
        self.part('Wool cuff',local(0,2,0),V([28,9.6,10])*scale,CREAM,orient,material=KNIT)
        for j in range(-7,8):
            x=j*1.93
            self.tube('Cuff rib',local(x,-2.6,4.78),local(x,6.6,4.78),1.16*scale,
                      'FFF2D9' if j%3 else 'F8E3C4',KNIT)

def build(arena,city,name):
    assert name(arena)=="Arena"
    # The source boats overlap the snowball. Move only the two on this pond.
    boats=[]
    for obj in city.findall('Item'):
        if name(obj)!='rowing-boat':continue
        cf=obj.find('Properties/CoordinateFrame[@name="CFrame"]')
        x,z=float(cf.findtext('X')),float(cf.findtext('Z'))
        if -601<x<-446 and -560<z<-470: boats.append((x,cf))
    assert len(boats)==2
    for (_,cf),(x,z) in zip(sorted(boats),[(-584,-514),(-480,-497)]):
        # Even the oars must stay outside the tapered foot at water level.
        local=TURN.T@(V([x,2.35,z])-AT)
        assert np.linalg.norm(local[[0,2]])>45
        cf.find('X').text=str(x)
        cf.find('Z').text=str(z)
    giant=Giant(arena)
    giant.body()
    giant.face()
    giant.cone()
    giant.bucket()
    giant.scarf()
    giant.arm(True)
    giant.arm(False)
    lo=np.min([a for _,a,b in giant.boxes],axis=0)
    hi=np.max([b for _,a,b in giant.boxes],axis=0)
    print('Pond giant',giant.count,'parts',lo.round(1),hi.round(1))
    assert 177 < hi[1]-ICE_Y < 183
    assert lo[0]>-640 and hi[2]<-350
    assert not giant.solids
    return giant
