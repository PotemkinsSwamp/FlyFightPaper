"""Fit the visible roll without changing the base classroom or the painted meshes."""
from math import cos, sin, pi, tan, hypot
from pathlib import Path
import sys
from xml.etree.ElementTree import SubElement
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'science-lab'))
from parts import Parts

# Projected outline of the four visible meshes, sampled in world studs.
CENTER = (-638.62, 227.05, -225.90)
MESHES = {
    '13-topper-front-left': (127101625254200, (-613.39,215.59,-246.45), (50.43,79.82,17.11)),
    '14-topper-front-right': (81407428244222, (-663.80,215.57,-246.45), (50.41,79.78,17.11)),
    '15-topper-back-left': (136856291898403, (-613.37,223.14,-217.28), (50.45,94.92,41.25)),
    '16-topper-back-right': (135038122457728, (-663.82,223.14,-217.29), (50.44,94.92,41.22)),
}


def fit_roll(arena,city,name):
    assert name(arena)=="Arena" and city in list(arena)
    visible={name(it):it for it in city.findall('Item')}
    for key,(mesh,position,size) in MESHES.items():
        obj=visible['tape-roll-tower/'+key]
        props=obj.find('Properties')
        assert str(mesh) in ''.join(props.itertext()), 'Recheck tape mesh'
        frame=np.array([float(v.text) for v in props.find('CoordinateFrame[@name="CFrame"]')])
        dims=[float(v.text) for v in props.find('Vector3[@name="size"]')]
        assert np.allclose(frame[:3],position,atol=.02) and np.allclose(dims,size,atol=.02)
        assert np.allclose(frame[3:].reshape(3,3),np.eye(3),atol=.001)
        for key in ('CanCollide','CanQuery','CanTouch'):
            value=props.find(f'bool[@name="{key}"]')
            if value is None:
                value=SubElement(props,'bool',name=key)
            value.text='false'

    m=Parts(arena)
    m.arena.find('Properties/string').text='TapeRollContact'
    center=np.array(CENTER)
    # The tape is a little oval. Each inner face is tangent to an ellipse.
    # Corners overlap only inside the material, never across the flight path.
    # The paper core flares slightly at both mouths. Only the central
    # 16 studs reach inward to the smaller measured diameter.
    for count,rx,ry,radius,depth in ((48,23.93,25.68,43.02,22.92),
                                     (32,23.96,25.73,26.55,24.74),
                                     (32,23.91,24.96,26.55,16.05)):
        for i in range(count):
            angle=2*pi*i/count
            u,v=cos(angle),sin(angle)
            normal=np.array([u,v,0])
            rot=np.array([[u,-v,0],[v,u,0],[0,0,1]])
            inner=hypot(rx*u,ry*v)
            outer=radius+(.30*v if count==48 else .96*v*v)
            width=2*outer*tan(pi/count)+.04
            m.part('Tape' if count==48 else 'Liner',
                   center+normal*((inner+outer)*.5),(outer-inner,width,depth),
                   '94BDD3',rot=rot,alpha=1)
    # The mounting block is part of the same four render meshes.
    m.part('Foot',(-638.60,184.58,-225.84),(100.4,17.62,57.9),'94BDD3',alpha=1)


def center_pickup(patch):
    # Restrict the change to this local XML copy. The visible token and
    # the two overhead ice sites read the same opening from Gameplay.
    old="""[14] = JSONTypes.map({
                    ["at"] = JSONTypes.array({
                        [1] = -650,
                        [2] = 228,
                        [3] = -238,
                    }),
                    ["box"] = JSONTypes.array({
                        [1] = 36,
                        [2] = 40,
                        [3] = 106,"""
    new=old.replace('-650',str(CENTER[0])).replace('228',str(CENTER[1])).replace('-238',str(CENTER[2]))
    patch('Gameplay',(old,new.replace('106,','24.8,')))
