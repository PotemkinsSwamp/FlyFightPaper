"""Build the first-place Jack Attack draft for the isolated ThreeMaps place."""
from pathlib import Path
from xml.etree import ElementTree as ET
import numpy as np
from scipy.spatial.transform import Rotation
from scipy.interpolate import PchipInterpolator

HERE=Path(__file__).parent
BUTTON='''            { "End with Jack Attack", function()
                Root:SetAttribute("DevFirstEmote",nil)
                Root:SetAttribute("DevRunnerUp",nil)
                Root:SetAttribute("JackAttackOnce",true)
                round("endMatch")
            end, studio=true, close=true },
'''
PICK='''    if RunService:IsStudio() and game.PlaceId==0 and Root:GetAttribute("JackAttackOnce") then
        Root:SetAttribute("JackAttackOnce",nil)
        Cutscene.chosen[1]="JackAttack"
    end
'''
# Seconds from light, knee, torso pitch, side, head pitch, turn, tilt, weight.
# The arm targets follow the rotating knob and box rim at runtime.
KEYS=np.array([
    [0,6,-2,1,4,0,4,0],[.42,12,-6,2,-13,12,4,.04],
    [.79,5,1,-2,-9,8,0,-.03],[1.37,11,-4,3,-14,13,2,.04],
    [2.42,13,-6,2,-12,10,4,.04],[2.94,17,-9,3,-18,12,6,.05],
    [3.06,6,3,0,3,0,-4,0],[3.21,7,2,0,2,0,-4,0],
    [3.42,11,-11,-6,-19,-14,-30,-.07],[3.61,17,-19,-9,-17,-24,-46,-.13],
    [3.75,17,-19,-9,-17,-24,-46,-.13],[4.04,13,-8,0,8,0,1,0],
    [4.15,14,-10,0,10,0,0,0],
    [4.29,15,-9,0,9,0,0,0],[4.43,26,19,3,-5,2,2,.045],
    [4.58,22,23,4,-12,2,6,.06],[4.9,10,4,4,-14,9,-7,.11],
    [5.26,17,-14,-3,-17,0,-12,-.02],[5.68,24,-23,-7,-15,-5,-17,-.10],
    [5.97,24,-23,-7,-15,-5,-17,-.10],[6.26,16,-14,-5,-20,1,-8,-.05],
    [6.55,17,-16,-4,-15,0,-9,-.04],[7.6,12,-11,-3,-20,1,-7,0],
    [11,12,-11,-3,-20,1,-7,0]])
curve=PchipInterpolator(KEYS[:,0],KEYS[:,1:])

def turn(x=0,y=0,z=0):
    return Rotation.from_euler('XYZ',[x,y,z],degrees=True).as_matrix()

def pose(t):
    knee,pitch,side,nod,yaw,tilt,shift=curve(t)
    crank=np.sin(2*np.pi*(.8*t+.18*t*t))*np.clip(min(t*4,(3-t)*5),0,1)
    chest=turn(pitch+2*crank,side*.5,side+2*crank)
    pose={'LowerTorso':np.eye(3),'UpperTorso':chest,'Head':turn(nod+2*crank,yaw,tilt)}
    for arm,d in [('Left',-1),('Right',1)]:
        pose[arm+'UpperArm']=turn(24,0,d*16)
        pose[arm+'LowerArm']=turn(54)
        pose[arm+'Hand']=turn(-12)
        hip=turn(knee*.5,0,5*d-shift*24)
        pose[arm+'UpperLeg']=hip
        pose[arm+'LowerLeg']=turn(-knee)
        pose[arm+'Foot']=(hip@turn(-knee)).T
    return pose,np.array([shift,-2*(1-np.cos(np.radians(knee*.5))),0])

def template(wind,parent):
    # Box in widths. Local -Z faces the audience. Lid and crank have their
    # own groups with local origins on the hinge and axle respectively.
    def vector(p,tag,key,data):
        v=ET.SubElement(p,tag,name=key)
        for k,n in zip(['X','Y','Z']+['R%d%d'%(i,j) for i in range(3) for j in range(3)],data):
            ET.SubElement(v,k).text=f'{n:.8g}'
    def prop(p,tag,key,val):
        ET.SubElement(p,tag,name=key).text=str(val)
    def fixed(p):
        for k in ('CanCollide','CanQuery','CanTouch','CastShadow','Anchored'):
            prop(p,'bool',k,'true' if k=='Anchored' else 'false')
    head,p=wind.insert(parent,'MeshPart','ClownHead')
    fixed(p)
    for k,num in [('MeshContent','128286094984913'),('TextureContent','123332899318423')]:
        ET.SubElement(ET.SubElement(p,'Content',name=k),'uri').text='rbxassetid://'+num
    for k in ('InitialSize','size'):
        vector(p,'Vector3',k,[2.4671278,3.8639908,2.5])
    def group(n):return wind.insert(parent,'Folder',n)[0]
    base,lid,crank=map(group,['Case','Lid','Crank'])
    red,blue,gold,navy=0xea2130,0x1656d8,0xffb522,0x102047
    def part(g,n,col,pos,size,shape=1,rot=None,metal=False):
        _,p=wind.insert(g,'WedgePart' if shape==-1 else 'Part',n)
        fixed(p)
        if shape!=-1:prop(p,'token','shape',shape)
        prop(p,'token','Material',1088 if metal else 272)
        prop(p,'Color3uint8','Color3uint8',0xff000000+col)
        vector(p,'Vector3','size',size)
        basis=rot if rot is not None else np.eye(3)
        vector(p,'CoordinateFrame','CFrame',[*pos,*basis.flatten()])
    part(base,'Floor',navy,(0,-.36,0),(1,.09,.87))
    for s in (-1,1):
        part(base,'Panel',blue,(0,0,.392*s),(.94,.73,.061))
        part(base,'Side',blue,(.464*s,0,0),(.065,.735,.81))
        part(base,'Skirt',red,(0,.36*s,0),(1.01,.087,.875))
        for j in (-1,1):
            part(base,'Edge',red,(.466*s,0,.394*j),(.084,.735,.09))
            for k in (-1,1):
                part(base,'Rivet',gold,(.465*s,.36*k,.44*j),(.07,)*3,0,metal=True)
    part(base,'Star',0xffcc12,(0,0,-.441),(.055,.31,.31),2,turn(0,90,0))
    for i in range(5):
        for s in (-1,1):
            pos=turn(0,0,i*72)@np.array([s*.048,.198,-.445])
            part(base,'Fold',0xffdf22 if s==1 else 0xffb208,pos,(.055,.208,.097),-1,turn(0,0,i*72)@turn(0,-s*90,0),True)
    part(lid,'Paint',blue,(0,0,-.42),(.894,.078,.769))
    for s in (-1,1):
        part(lid,'Rail',red,(.467*s,0,-.42),(.082,.103,.84))
        part(lid,'Rail',red,(0,0,-.42+.392*s),(.891,.104,.085))
        part(base,'Hinge',gold,(.32*s,.419,.421),(.22,.084,.084),2,metal=True)
    part(crank,'Axle',gold,(-.06,0,0),(.17,.086,.086),2,metal=True)
    part(crank,'Hub',gold,(0,0,0),(.065,.139,.139),2,metal=True)
    part(crank,'Lever',gold,(0,-.117,0),(.055,.253,.059),metal=True)
    part(crank,'Stem',gold,(-.091,-.234,0),(.214,.066,.066),2,metal=True)
    part(crank,'Handle',red,(-.21,-.234,0),(.194,)*3,0)

def install(root,client,named,add,module,patch,wind):
    match='{ "Match", {\n'
    patch(module('DevTools'),match,match+BUTTON)
    choose='Cutscene.choose(winners, seed)\n'
    patch(module('WinnersCutscene'),choose,choose+PICK)
    line='cue.player.Volume = volumeAt(cue.keys, t) * scale'
    patch(module('WinnersSound'),line,line+' * (if cue.keys[1] == track then WinnersSound.jackGain or 1 else 1)')
    mod=add(named(client,'emotes','Folder'),'ModuleScript','JackAttack',(HERE/'JackAttack.luau').read_text('utf8'))
    template(wind,mod)
    named(root,'Assets','Folder').append(wind.bake('JackAttackClip',pose))
