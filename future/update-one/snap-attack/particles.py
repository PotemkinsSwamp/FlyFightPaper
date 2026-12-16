"""Bake the clockwork trail particles into local meshes, using the Rex export path."""
from pathlib import Path
import sys,math,os,shutil
import numpy as np
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent/'wind-up-rex'))
import model as rex

def uv(u,v):
    return (12+u*232,12+v*232)

def ring_tooth():
    # Annular rim with four open spokes. The two faces share the same brass.
    n=14
    def contour(z,root,r):
        points=[]
        for i in range(n):
            for a,rad in [(-.305,root),(-.214,r),(.214,r),(.305,root)]:
                t=math.tau*(i+a)/n
                points.append([rad*math.cos(t),rad*math.sin(t),z])
        return points
    def bore(z,r):
        pts=contour(z,r,r)
        return pts
    def face(x,y,z):return uv(.5+x/2,.5-y/2)
    def wall(x,y,z):return (326,125+540*z)
    loops=[contour(-.15,.802,.957),contour(-.104,.84,1),contour(.104,.84,1),contour(.15,.802,.957),
           bore(.15,.636),bore(.098,.59),bore(-.098,.59),bore(-.15,.636)]
    stride=len(loops[0]);quads=[]
    for l in range(len(loops)):
        for j in range(stride):
            a=l*stride+j;b=l*stride+(j+1)%stride
            z=((l+1)%len(loops))*stride
            paint=face if l in (3,7) else wall if l in (1,5) else lambda x,y,z:(271,175)
            quads.append(([a,b,z+(j+1)%stride,z+j],paint))
    rex.add(27,np.array(loops).reshape(-1,3),quads)
    for i in range(4):
        ang=i*math.pi/2
        def locate(x,y,h):
            return [x*math.cos(ang)-y*math.sin(ang),x*math.sin(ang)+y*math.cos(ang),h*.092]
        rex.rolled_plate(27,[(.14,-.086),(.648,-.105),(.648,.105),(.14,.086)],locate,face,[wall,wall,face],.72,.95)
    rex.circle(24,2,(0,0,0),[(-.207,.209),(-.161,.258),(.161,.258),(.207,.209)],16,face,[wall,wall,wall],face)

def spring():
    # Same five-turn path as tools/art/toys.py, spring_rider. Run along X for tumbling.
    rows=[]
    for u in np.linspace(0,1,81):
        t=u*math.tau*5
        center=np.array([(u-.5)*65,16*math.cos(t),16*math.sin(t)])
        tangent=np.array([65/(math.tau*5),-16*math.sin(t),16*math.cos(t)])
        axis=np.array([0,math.cos(t),math.sin(t)])
        other=np.cross(tangent/np.linalg.norm(tangent),axis)
        rows.append([center+3.35*(axis*math.cos(j*math.pi/3)+other*math.sin(j*math.pi/3)) for j in range(6)])
    def wire(k,j):
        a=np.array(rows[k][j]);b=np.array(rows[k][(j+1)%6]);c=np.array(rows[k+1][j])
        d=np.linalg.pinv(np.stack([b-a,c-a],axis=1))
        def sample(x,y,z):
            f,g=d@(np.array([x,y,z])-a)
            return (402+30*math.sin(.05*(k+g)),12+228*(j+f)/6)
        return sample
    rex.rings(27,rows,lambda *p:(400,120),wire)

if __name__=='__main__':
    # The exporter normally writes into the skin directory. Redirect only this process.
    rex.here=here
    for name,draw in [('Cog',ring_tooth),('Spring',spring)]:
        rex.objects.clear()
        draw()
        rex.export(name,rex.objects)
        print(name,sum(len(t) for n,v,t,u in rex.objects),'triangles')
