"""Offline Studio XML parts for the lab. All positions are in studs, Y up."""
import math
from contextlib import contextmanager
import xml.etree.ElementTree as ET
import numpy as np

I = np.eye(3)
V = np.asarray
WOOD, OAK, TOP, METAL, WHITE, GLASS = 'DEA260','B6743C','28303B','8DA3AF','FFFAE7','ACDEF0'
RED, BLUE, GOLD, GREEN, INK = 'E65032','258AC4','FFBD41','46C697','243B4C'
COLORS = [RED, BLUE, GOLD, GREEN, '9968D7','F07496']

def prop(p, tag, name, value):
    a = ET.SubElement(p, tag, name=name)
    if isinstance(value, (list, tuple, np.ndarray)):
        for key, x in zip(['X','Y','Z'] + ['R%d%d'%(j,k) for j in range(3) for k in range(3)],value):
            ET.SubElement(a, key).text = f'{x:.6f}'
    else:
        a.text = str(value)
    return a

def item(parent, kind, name):
    obj = ET.SubElement(parent,'Item',{'class':kind})
    prop(ET.SubElement(obj,'Properties'),'string','Name',name)
    return obj

def basis(direction, hint=(0,1,0)):
    x=np.array(direction,dtype=float)
    x/=np.linalg.norm(x)
    if abs(np.dot(x,hint))>.999:
        hint=(0,0,1)
    z=np.cross(x,hint)
    z/=np.linalg.norm(z)
    return np.column_stack([x,np.cross(z,x),z])

def yaw(angle):
    c,s=math.cos(angle),math.sin(angle)
    return V([[c,0,s],[0,1,0],[-s,0,c]])

class Parts:
    def __init__(self, parent):
        self.arena=item(parent,'Model','Arena')
        self.parent=self.arena
        self.solids=[]
        self.count=0
        self.offset=np.zeros(3)

    @contextmanager
    def raised(self,height):
        self.offset[1]+=height
        try:
            yield
        finally:
            self.offset[1]-=height

    def group(self,name):
        self.parent=item(self.arena,'Model',name)

    def part(self,name,pos,size,color,rot=I,shape=1,alpha=0,solid=True,material=272):
        pos=self.offset+pos
        assert 0<min(size) and max(size)<=2048 and np.allclose(rot.T@rot,I,atol=1e-6) and np.linalg.det(rot)>0
        obj=item(self.parent,'Part',name)
        p=obj.find('Properties')
        prop(p,'CoordinateFrame','CFrame',list(pos)+list(rot.ravel()))
        prop(p,'Vector3','size',size)
        prop(p,'token','shape',shape)
        prop(p,'Color3uint8','Color3uint8',0xff000000+int(color,16))
        prop(p,'token','Material',material)
        prop(p,'token','TopSurface',0)
        prop(p,'token','BottomSurface',0)
        prop(p,'float','Transparency',alpha)
        prop(p,'bool','Anchored','true')
        prop(p,'bool','CanTouch','false')
        for k in ('CanCollide','CanQuery'):
            prop(p,'bool',k,str(solid).lower())
        if alpha>0 or not solid:
            prop(p,'bool','CastShadow','false')
        if solid:
            self.solids.append((name,V(pos),V(size)*.5,rot))
        self.count+=1
        return obj

    def cyl(self,name,x,y,z,r,h,color,**kw):
        return self.part(name,(x,y+h/2,z),(h,2*r,2*r),color,basis([0,1,0]),1+1,**kw)

    def sphere(self,name,pos,r,color,**kw):
        return self.part(name,pos,(2*r,)*3,color,shape=0,**kw)

    def beam(self,name,a,b,w,d,color,round=False,**kw):
        a,b=V(a),V(b)
        return self.part(name,(a+b)/2,(np.linalg.norm(b-a),w,d),color,basis(b-a),2 if round else 1,**kw)

    def ring(self,name,pos,r,thick,color,axis='y',n=20,**kw):
        # Open centers, with the short sticks tangent to the circle.
        u,v={'x':(1,2),'y':(0,2),'z':(0,1)}[axis]
        pts=[]
        for t in np.arange(n)*math.tau/n:
            pt=np.array(pos,dtype=float)
            pt[u]+=math.cos(t)*r
            pt[v]+=math.sin(t)*r
            pts.append(pt)
        for a,b in zip(pts,pts[1:]+pts[:1]):
            self.beam(name,a,b,thick,thick,color,**kw)
