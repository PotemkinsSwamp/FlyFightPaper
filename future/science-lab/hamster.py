"""Original Room 14 pet. Native articulated parts, no downloaded scripts or mesh IDs."""
from parts import Parts, V, I, basis, item, prop, yaw, ET
from math import sin,cos


def roll(a):
    return V([[cos(a),-sin(a),0],[sin(a),cos(a),0],[0,0,1]])


def tilt(a):
    return V([[1,0,0],[0,cos(a),-sin(a)],[0,sin(a),cos(a)]])


def hamster():
    root=ET.Element('roblox',version="4")
    m=Parts(root)
    model=m.arena
    model.set("referent","LABPET")
    model.find('Properties/string').text='LabHamster'
    parts={}
    def make(name,p,size,color,orient=I,alpha=0,flat=False):
        obj=m.part(name,p,size,color,orient,solid=False,alpha=alpha)
        obj.set('referent','PET'+str(m.count))
        props=obj.find('Properties')
        props.find('bool[@name="Anchored"]').text='true' if name=='Root' else 'false'
        prop(props,'bool','Massless','true')
        if not flat and alpha==0:
            mesh=item(obj,'SpecialMesh','Round')
            prop(mesh.find('Properties'),'token','MeshType',3)
        return obj

    def joint(a,b,offset,rot=I,move=False):
        obj=item(b,'Motor6D' if move else 'Weld','Joint' if move else 'Mount')
        props=obj.find('Properties')
        prop(props,'Ref','Part0',a.get('referent'))
        prop(props,'Ref','Part1',b.get('referent'))
        prop(props,'CoordinateFrame','C0',[*offset,*rot.ravel()])
        prop(props,'CoordinateFrame','C1',[0,0,0,*I.ravel()])

    def bone(name,parent,where):
        b=make(name,where,(.3,.3,.3),'FFFFFF',alpha=1)
        parts[name]=(b,V(where))
        if parent:
            base,p=parts[parent]
            joint(base,b,V(where)-p,move=True)
        return name

    def detail(parent,name,center,size,color,rot=I,flat=False):
        base,p=parts[parent]
        b=make(name,V(center)+p,size,color,rot,flat=flat)
        joint(base,b,center,rot)
        return b

    coat='D48642'
    amber='EEA652'
    biscuit='F7B865'
    cream='FFE9C7'
    pink='F3A389'
    sole='CE7669'
    black='291A20'
    bone('Root',None,(0,0,0))
    bone('Hips','Root',(0,0,6))
    bone('Chest','Hips',(0,0,0))
    bone('Head','Chest',(0,3.9,-8))
    bone('Tail','Hips',(0,0,16.4))
    detail('Hips','Saddle',(0,.75,.7),(22,19,23.5),coat)
    detail('Hips','Tummy',(0,-2,.75),(21.1,15.7,22.7),cream)
    detail('Tail','Puff',(0,.45,2.2),(5,4.6,5.6),cream)
    detail('Chest','Shoulders',(0,1.3,-1.5),(21.6,18.2,19.8),amber)
    detail('Chest','Bib',(0,-2.15,-3.5),(20.4,15.3,19),cream)
    detail('Head','Hood',(0,.5,-2.1),(23.7,18.7,19.6),amber)
    detail('Head','Chin',(0,-3,-3.8),(22.6,12.3,17.4),cream)
    detail('Head','Blaze',(0,1.47,-3.75),(7.4,17.1,16.6),'FFF2D5',tilt(-.14))
    bone('Snout','Head',(0,2.9,-19.45))
    bone('Jaw','Head',(0,.6,-18))
    detail('Jaw','Smile',(0,-.36,-1.84),(4.3,2.9,2.3),'55232B')
    detail('Jaw','Tongue',(0,-1.01,-2.65),(2.45,1.44,.95),'F27B86',tilt(-.3))
    detail('Snout','Nose',(0,.43,-2.74),(2.67,1.67,1.72),'BA5260')
    detail('Snout','Shine',(-.35,.87,-3.39),(.73,.29,.24),'FFD4BD')
    for side,key in [(-1,'L'),(1,'R')]:
        def pt(x,y,z):return (x*side,y,z)
        ear=bone('Ear'+key,'Head',pt(8.2,10,-9.2))
        for label,xyz,dims,col in [('Rim',(1,1.3,0),(6.7,7.3,3.45),coat),
                                    ('Inside',(1,1.32,-1.03),(5.4,5.55,2.14),'D47162'),
                                    ('Fold',(.8,1,-1.52),(4,3.8,1.6),'FFA593')]:
            detail(ear,label,pt(*xyz),dims,col,roll(-.36*side))
        detail('Head','Cheek',pt(6.23,-2.65,-6.1),(11.6,10.3,11.55),cream)
        brow=bone('Brow'+key,'Head',pt(5.4,8.3,-17.55))
        detail(brow,'Brow fur',(0,0,0),(5.0,1.18,1.35),'773D22',yaw(-.36*side))
        detail('Head','Freckle',pt(7.4,-2.18,-11.63),(2.68,1.17,.46),'F6AE95',yaw(-.25*side))
        eye=bone('Eye'+key,'Head',pt(5.47,5.1,-18.23))
        detail(eye,'Iris',(0,0,0),(3.37,4.02,3.32),black)
        detail(eye,'Catchlight',(-.45,.75,-1.43),(1.07,1.07,.61),'FFFAF2')
        detail(eye,'Glint',(.45,-.66,-1.53),(.44,.44,.27),'E8BFA5')
        detail('Snout','Muzzle',pt(1.48,-.62,-.75),(4.9,3.8,4.15),'FFF5DC')
        for i in (0,1):
            f=V(pt(3.16,-.68-i*.43,-1.55))
            t=V(pt(11.83-i*.6,-.1-i*2.8,-2.2+i*.34))
            detail('Snout','Whisker',(f+t)*.5,(float(((f-t)**2).sum()**.5),.14,.14),'744630',basis(t-f))
        for hind in (True,False):
            upper,lower,foot=('Thigh','Shin','Foot') if hind else ('Arm','Forearm','Paw')
            u=bone(upper+key,'Hips' if hind else 'Chest',pt(7.55,-.8,8 if hind else -5.7))
            l=bone(lower+key,u,pt(8,-6.1,6 if hind else -4.4))
            f=bone(foot+key,l,pt(7.4,-11.1,8 if hind else -9))
            toes=bone(('HindDigits' if hind else 'Digits')+key,f,pt(7.4,-11.1,5.7 if hind else -11))
            detail(u,'Haunch' if hind else 'Sleeve',(0,-2.55,0),
                   (8.75,11.8,10.3) if hind else (5.9,10.2,6.5),coat if hind else amber)
            detail(u,'Knee' if hind else 'Elbow',(0,-6.25,0),
                   (7.35,6.3,7.7) if hind else (5.65,5.55,5.7),biscuit)
            detail(l,'Sock',(0,-2.86,0),(5.6 if hind else 4.95,8.5,5.3),cream)
            detail(l,'Hock' if hind else 'Wrist',(0,-5.88,.24),(4.15,4.4,4.45),'FFDBB2')
            detail(f,'Palm',(0,0,-.64),(5.4 if hind else 4.96,3.36,6.2 if hind else 5.23),pink)
            detail(f,'Pad',(0,-1.42,-.6),(3.5,.72,3.1),sole)
            for j in (-1,0,1):
                detail(toes,'Toe',(1.47*j,-.27,-1.04+abs(j)*.32),(1.76,1.97,2.74),'FFB8A1',
                       yaw(-.12*j))
                detail(toes,'Nail',(1.56*j,-.47,-2.16+abs(j)*.32),(.86,.95,1.19),'FFE7CD',
                       yaw(-.12*j)@tilt(-.35))
    prop(model.find('Properties'),'Ref','PrimaryPart',parts['Root'][0].get('referent'))
    assert len(parts)==29
    return model


if __name__=='__main__':
    pet=hamster()
    print(len(pet.findall('Item')),'parts,',len(list(pet.iterfind('.//Item[@class="Motor6D"]'))),'motors')
