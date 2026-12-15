"""Portable heater. Offline Roblox parts in studs, face toward +Z. See heater.html."""
from math import sin, cos, pi
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'science-lab'))
from parts import Parts, basis

ENAMEL, EDGE, SEAM = 'F2D5AD','FFE3BE','A17554'
STEEL, DARK, RUBBER = '78777D','37323A','28252D'
RED, COPPER = 'C31D15','943A1F'
METAL = 1088
SIGNS = (-1,1)

class Heater(Parts):
    def __init__(self,parent):
        super().__init__(parent)
        self.arena.find('Properties/string').text='RoomHeater'

    def box(self,key,x,y,z,w,h,d,col,**kw):
        self.part(key,(x,y,z),(w,h,d),col,solid=False,**kw)

    def wire(self,key,a,b,d,col,metal=False):
        self.beam(key,a,b,d,d,col,round=True,solid=False,material=METAL if metal else 272)

    def path(self,key,points,d,col,metal=False):
        # Extend curved joins to the mitre. The tangent ends stay flush.
        points=np.array(points,dtype=float)
        for i,(a,b) in enumerate(zip(points,points[1:])):
            step=(b-a)/np.linalg.norm(b-a)*d*.15
            self.wire(key,a-step*(i>0),b+step*(i<len(points)-2),d,col,metal)

    def disc(self,key,x,y,z,d,depth,col,**kw):
        self.box(key,x,y,z,depth,d,d,col,rot=basis((0,0,1)),shape=2,**kw)

    def soft(self,key,x,y,z,w,h,d,r,col):
        # A single middle panel, two short rails and four round corners.
        # Slight offsets keep the embedded halves of the rounds behind the face.
        self.box(key,x,y,z,w-2*r,h,d,col)
        for side in SIGNS:
            u=x+side*(w/2-r)
            self.box(key+'Side',u+side*r/2,y,z,r,h-2*r,d,col)
            for sign in SIGNS:
                self.disc(key+'Roll',u,y+sign*(h/2-r),z,r*2,d-.045,col)

    def rim(self,key,x,y,z,w,h,r,d,col):
        for sign in SIGNS:
            for axis in SIGNS:
                # Two straight tangent runs and rounded quarter corners.
                if axis==1:
                    self.wire(key,(x-w/2+r,y+sign*h/2,z),(x+w/2-r,y+sign*h/2,z),d,col,True)
                    self.wire(key,(x+sign*w/2,y-h/2+r,z),(x+sign*w/2,y+h/2-r,z),d,col,True)
                self.path(key,[(x+axis*(w/2-r+r*cos(t)),y+sign*(h/2-r+r*sin(t)),z)
                              for t in np.linspace(0,pi/2,5)],d,col,True)

    def shell(self):
        # Broad uninterrupted enamel skin with a separate rolled front and rear cover.
        self.soft('Case',0,14.25,-1.6,36,23.5,10.35,4.6,ENAMEL)
        self.soft('BackEdge',0,14.25,-6.98,35.44,22.94,.45,4.32,ENAMEL)
        self.soft('Seam',0,14.25,3.66,35.86,23.36,.17,4.53,SEAM)
        self.soft('Face',0,14.25,4.29,36,23.5,1.09,4.6,ENAMEL)
        self.soft('FrontRoll',0,14.25,5.24,35.86,23.36,.82,4.53,ENAMEL)
        self.soft('FrontLip',0,14.25,5.83,35.26,22.76,.39,4.23,ENAMEL)
        self.soft('Porcelain',0,14.25,6.11,34.56,22.06,.19,3.88,ENAMEL)
        for s in SIGNS:
            for v in SIGNS:
                x,z=s*14.1,v*4.7
                for h,r in [(0,2.6),(.65,2.43),(1.3,2.26),(1.95,2.09)]:
                    self.cyl('RubberFoot',x,h,z,r,.66,RUBBER,solid=False)
            for y in (10.2,17.95):
                for i in range(5):
                    z=-4.65+i*1.47
                    self.box('Vent',18.025*s,y,z,.09,3.5,.44,RUBBER)
                    self.box('VentEdge',18.078*s,y,z+.24,.065,3.4,.085,EDGE)
            for y in (7.9,20.6):
                self.wire('SideBolt',(17.97*s,y,-5.87),(18.13*s,y,-5.87),.78,STEEL,True)

    def handle(self):
        for s in SIGNS:
            x=s*8.55
            self.box('Shoe',x,26.15,0,4.1,.34,3.55,STEEL,material=METAL)
            for z in SIGNS:
                self.cyl('Bolt',x+s*1.34,26.32,z*1.08,.24,.16,DARK,solid=False)
            self.path('Bend',[(x,26.3,0)]+[(s*(5.55+3*cos(t)),27.85+3*sin(t),0)
                       for t in np.linspace(0,pi/2,7)],2.1,STEEL,True)
        self.wire('Grip',(-5.6,30.85,0),(5.6,30.85,0),2.65,RUBBER)
        for s in SIGNS:
            self.wire('Sleeve',(s*5.37,30.85,0),(s*5.68,30.85,0),2.76,DARK)

    def grille(self):
        x,y=-2.6,13.55
        self.soft('Inset',x,y,6.43,25.5,18.8,.53,2.95,DARK)
        self.soft('Reflector',x,y,6.72,23.2,16.5,.15,2,'413436')
        self.rim('Bezel',x,y,6.98,24.5,17.8,2.55,1.03,DARK)
        self.rim('Cage',x,y,7.59,23.5,16.8,2.13,.56,STEEL)
        for h in (9.35,13.55,17.75):
            self.wire('Filament',(x-10.2,h,7.48),(x+10.2,h,7.48),1.8,'5F5753')
            for s in SIGNS:
                self.wire('Ferrule',(x+s*10,h,7.48),(x+s*11.43,h,7.48),2.07,COPPER)
            for k in range(-8,9):
                a=x+k*1.16
                self.wire('Winding',(a-.065,h,7.48),(a+.065,h,7.48),1.84,'AF6738')
        for k in range(-3,4):
            u=x+k*2.92
            self.path('Upright',[(u,y-8.4,7.4),(u,y-8.2,8.27),(u,y-7.66,9.25),
                                 (u,y+7.66,9.25),(u,y+8.2,8.27),(u,y+8.4,7.4)],.53,DARK,True)
        for k in (-1.5,-.5,.5,1.5):
            v=y+k*4.1
            self.path('Crossbar',[(x-11.75,v,7.4),(x-11.5,v,8.04),(x-11,v,8.87),
                                  (x+11,v,8.87),(x+11.5,v,8.04),(x+11.75,v,7.4)],.53,STEEL,True)

    def controls(self):
        x,y=13.85,14.1
        self.disc('Socket',x,20.2,6.48,2.9,.65,COPPER)
        self.disc('Lens',x,20.2,6.97,2.19,.36,'AD3717')
        self.disc('DialSeat',x,y,6.3,5.4,.39,RUBBER)
        self.disc('Dial',x,y,6.91,5.2,1.21,RED)
        for i in range(24):
            t=i*pi/12
            self.disc('Knurl',x+2.54*sin(t),y+2.54*cos(t),6.89,.23,1.06,'9E1713')
        self.box('Index',x,y+1.11,7.56,.19,2.24,.12,EDGE)
        for t in np.linspace(-.98,.98,5):
            self.wire('Tick',(x+3*sin(t),y+3*cos(t),6.25),
                      (x+3.85*sin(t),y+3.85*cos(t),6.25),.19,RUBBER)

    def rear(self):
        self.soft('RearSeal',0,14.25,-7.24,31.32,20.12,.14,2.06,SEAM)
        self.soft('Panel',0,14.25,-7.46,31,19.8,.4,1.9,ENAMEL)
        for s in SIGNS:
            for v in SIGNS:
                self.disc('Screw',s*14,14.25+v*8.48,-7.74,1.02,.22,STEEL,material=METAL)
                self.box('Slot',s*14,14.25+v*8.48,-7.87,.62,.115,.08,RUBBER)
            for j in range(5):
                y=13.7+j*1.81
                self.box('AirSlot',s*6.71,y,-7.72,12,1.25,.16,DARK)
                self.box('Louver',s*6.71,y-.39,-7.96,12,.55,.52,ENAMEL,
                         rot=basis((1,0,0),(0,1,.54)))
            self.box('Clip',s*8.66,8.98,-8.46,1.04,5.62,1.69,STEEL,material=METAL)
        for r in (1.01,2.01):
            for s in SIGNS:
                self.wire('Coil',(-9.5,8.98+s*r,-8.5),(9.5,8.98+s*r,-8.5),.82,RUBBER)
                self.path('Turn',[(s*(9.5+r*cos(t)),8.98+r*sin(t),-8.5)
                                  for t in np.linspace(-pi/2,pi/2,9)],.82,RUBBER)
        self.path('Lead',[(9.5,6.97,-8.5),(11.9,6.97,-8.5),(12.75,6.13,-8.6),
                          (12.75,2.1,-8.7),(12,1.1,-8.9),(9.6,.4,-9.4),(8,-.2,-9.4)],.8,RUBBER)

def heater(parent):
    m=Heater(parent)
    m.offset[1]=.6
    for module in [m.shell,m.handle,m.grille,m.controls,m.rear]:
        module()
    # The foot and grille are the critical fits. No change to the game's collisions.
    edges={}
    for obj in m.arena.findall('Item'):
        props=obj.find('Properties')
        name=props.findtext('string')
        frame=np.array([float(n.text) for n in props.find('CoordinateFrame')])
        extent=np.abs(frame[3:].reshape(3,3)) @ np.array([float(v.text) for v in props.find('Vector3')])/2
        edges.setdefault(name,[]).append((frame[:3]-extent,frame[:3]+extent))
    for key,n in {'Filament':3,'Tick':5,'Vent':20,'Louver':10,'Knurl':24,'Clip':2,'Grip':1}.items():
        assert len(edges[key])==n,key
    assert sum(abs(low[1]-.6)<1e-5 for low,_ in edges['RubberFoot'])==4
    assert max(high[2] for _,high in edges['Filament']) < min(
        low[2] for low,high in edges['Crossbar'] if high[0]-low[0]>20)
    assert not m.solids
    return m
