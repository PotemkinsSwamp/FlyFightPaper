"""Seated Toybox emote and a cleaned, articulated Creator Store teddy."""
from pathlib import Path
import json
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.spatial.transform import Rotation
from xml.etree import ElementTree as ET

HERE=Path(__file__).parent
BUTTON='''            { "End with Bear Hug", function()
                Root:SetAttribute("DevFirstEmote",nil)
                Root:SetAttribute("DevRunnerUp",nil)
                Root:SetAttribute("BearOnce",true)
                round("endMatch")
            end, studio=true, close=true },
'''
PICK='''    if RunService:IsStudio() and game.PlaceId==0 and Root:GetAttribute("BearOnce") then
        Root:SetAttribute("BearOnce",nil)
        Cutscene.chosen[2],Cutscene.chosen[3]="BearHug","BearHug"
    end
'''
# Feet and hips from the game's cross-legged So Close seat.
seat={
    'LowerTorso':(30.089,4.068,-3.738),
    'LeftUpperLeg':(122.317,51.264,-49.683),'RightUpperLeg':(119.006,-41.253,44.592),
    'LeftLowerLeg':(-132.237,-2.462,3.213),'RightLowerLeg':(-118.691,.562,-5.058),
    'LeftFoot':(-32.394,12.613,17.624),'RightFoot':(-32.832,-18.511,-28.587)}
# Look at the bear, nuzzle, check first place, hesitate, pull it closer.
# time, chest pitch / yaw / roll, head pitch / yaw / roll, squeeze
beats=np.array([
    [0,     0,  0,  0, -21, -9,  4, 0],
    [.28,   4,  0,  2, -13,-12,  7, 0],
    [.68,  -9,  0, -5, -11, -4,-21, 1],
    [.83,  -6,  0, -4, -10, -5,-17,.88],
    [1.11, -7,  0, -4, -11, -5,-18,.91],
    [1.46,  1,  4, -1,   2, 12, -6,.15],
    [1.73,  3, 10,  2,  12, 35,  5,.05],
    [2.20,  2,  9,  2,  10, 34,  3,.06],
    [2.53, -3,  4,  0,  -9,  8, -2,.10],
    [2.88, -5,  0, -2, -17, -8, -3,.14],
    [3.13,  2,  0,  2, -15,-12,  4, 0],
    [3.53,-12,  0, -6, -12, -4,-23, 1],
    [3.72, -9,  0, -5, -10, -4,-20,.88],
    [4.25,-10,  0, -6, -11, -4,-21,.95],
    [4.80, -7,  0, -5, -13, -6,-18,.72],
    [5.66, -2,  0, -2, -18, -9, -9,.24],
    [6.73,  0,  0,  3, -15, -8, -4,.15],
    [7.25, -8,  0, -4, -12, -5,-17,.87],
    [7.55, -7,  0, -4, -10, -6,-15,.77],
    [8.84, -5,  0, -3, -11, -6,-14,.65],
    [9.82, -4,  0,  0, -17,-10, -6,.27],
    [10.7, -5,  0, -2, -12, -7,-12,.51],
    [12.2, -6,  0, -4, -11, -6,-16,.75],
    [14,   -4,  0, -1, -16, -5,-10,.39]])
sample=PchipInterpolator(beats[:,0],beats[:,1:])
def turn(x=0,y=0,z=0):
    return Rotation.from_euler("XYZ",[x,y,z],degrees=True).as_matrix()

def pose(t,side=1):
    lean,yaw,roll,pitch,look,cock,hug=sample(t)
    p={k:turn(*v) for k,v in seat.items()}
    p["UpperTorso"]=p["LowerTorso"].T@turn(.54*lean+.8*np.sin(3*t),yaw*side,(.38*roll+7*hug)*side)
    p["Head"]=turn(pitch,look*side,cock*side*.83)
    for limb,s in [('Left',-1),('Right',1)]:
        p[limb+"UpperArm"]=turn(38+10*hug,s*26,s*20)
        p[limb+"LowerArm"]=turn(49+17*hug,0,-s*28)
        p[limb+"Hand"]=turn(-6,0,0)
    return p,np.zeros(3)

def clips(wind):
    return [wind.bake("BearHugClip",pose,14),wind.bake("BearHugRightClip",lambda t:pose(t,-1),14)]

def body():
    # The prop uses the same pressure curve as the native joint tracks.
    values=','.join(str(round(float(sample(t/30)[-1]),4)) for t in range(421))
    return (HERE/'BearHug.luau').read_text('utf8').replace('HUG_CURVE','{'+values+'}')

def install(root,client,named,add,module,patch,wind):
    match='{ "Match", {\n'
    patch(module('DevTools'),match,match+BUTTON)
    choose='Cutscene.choose(winners, seed)\n'
    patch(module('WinnersCutscene'),choose,choose+PICK)
    mod=add(named(client,'emotes','Folder'),'ModuleScript','BearHug',body())
    mod.append(teddy(wind))
    named(root,'Assets','Folder').extend(clips(wind))

def teddy(wind):
    # Creator Store 13308084894, only the 19 primitive body pieces. Each
    # entry is the effective size, translation and basis in the bear's frame.
    src=json.loads((HERE/'store-parts.json').read_text())
    template,_=wind.insert(ET.Element('root'),'Model','Teddy')
    groups={}
    honey=0xB35D30
    light=0xCA763C
    beige=0xFFCF93
    pad=0x753521
    cocoa=0x411D16
    ink=0x21121A
    red=0xDB1532
    def part(group,name,pos,color,size=None,angles=(0,0,0),matte=True,box=False):
        if group not in groups:
            groups[group]=wind.insert(template,'Folder',group)[0]
        node,props=wind.insert(groups[group],'Part',name)
        def field(kind,key,value):
            ET.SubElement(props,kind,name=key).text=str(value)
        for key in ('CanCollide','CanQuery','CanTouch','CastShadow'):
            field('bool',key,'false')
        field('bool','Anchored','true')
        field('token','shape',1)
        field('token','Material',256 if matte else 272)
        field('Color3uint8','Color3uint8',color+0xff000000)
        def vector(key,tag,values,axis):
            out=ET.SubElement(props,tag,name=key)
            for key,val in zip(axis,values,strict=True):
                ET.SubElement(out,key).text=f'{val:.7g}'
        if size is None:size=src[name][:3]
        vector('size','Vector3',size,'XYZ')
        rot=turn(*angles) if angles is not None else np.array(src[name][6:]).reshape((3,3))
        vector('CFrame','CoordinateFrame',[*pos,*rot.flatten()],list('XYZ')+['R'+str(i)+str(j) for i in range(3) for j in range(3)])
        if not box:
            _,mesh=wind.insert(node,'SpecialMesh','Plush')
            ET.SubElement(mesh,'token',name='MeshType').text='3'
    # All positions are local to their moving group. Widen the original
    # sphere for the cheeks and shorten the high belly to expose both feet.
    def scaled(key,*factors):return np.array(src[key][:3])*factors
    part('Body','Belly',(0,0,0),honey,scaled('Belly',.81,.76,1.27))
    part('Body','Bib',(0,-.02,-.40),light,angles=None)
    part('Face','Head',(0,0,0),light,scaled('Head',1.35,1.08,1))
    part('Face','Muzzle',(0,-.115,-.50),beige,scaled('Muzzle',1.29,1.04,.56))
    part('Face','Nose',(0,-.014,-.645),cocoa,(.246,.177,.125),matte=False)
    part('Face','Nose glint',(-.044,.018,-.70),0xFFE2B6,(.053,.023,.015),matte=False)
    part('Face','Smile',(0,-.166,-.651),cocoa,(.026,.171,.022),box=True)
    for i in range(5):
        part('Face','Seam',(0,.23+.066*i,-.544*np.sqrt(1-((.23+.066*i)/.587)**2)),honey,(.016,.05,.016))
    for side,s in [('Left',-1),('Right',1)]:
        ear=side+'Ear'
        part(ear,ear,(0,0,0),honey,scaled(ear,3.3,1.63,1.63),(0,90,0))
        part(ear,'Inner ear',(0,0,-.067),beige,(.404,.413,.188))
        eye=side+'Eye'
        part('Open',eye,(s*.29,.102,-.518),ink,scaled(eye,.59,.7,.52),matte=False)
        part('Open','Gleam',(s*.29-.022,.133,-.581),0xFFFFF0,(.041,.041,.021),matte=False)
        for k in (-1,0,1):
            part('Closed',side+'Lid',(s*.301+k*.063,.108-.026*k*k,-.52+k*s*.018),ink,
                 (.099,.051,.061),(0,-s*19,-k*30),False)
        for k in range(4):
            part('Face','Smile',(s*(.023+.047*k),-.245+.009*k*k,-.638+.004*k*k),
                 cocoa,(.066,.026,.029),(0,-s*6*k,s*(k*15+4)),False)
        part('Bow','Ribbon',(s*.206,.01,0),red,(.43,.31,.19),(0,0,10*s))
        part('Bow','Fold',(s*.194,.02,-.082),0xA8112C,(.21,.035,.032),(0,0,10*s))
        part('Bow','Tail',(s*.11,-.164,.028),red,(.148,.39,.078),(0,0,22*s),box=True)
        arm=side+'Arm'
        part(arm,arm,(0,0,0),honey,scaled(arm,.8,.87,.83),None)
        foot=side+'Foot'
        leg=side+'Leg'
        part(foot,leg,(0,.012,.33),honey,angles=None)
        part(foot,foot,(0,0,0),light,scaled(foot,1.21,1.35,1.04),None)
        part(foot,side+'Sole',(0,0,-.216),beige,scaled(side+'Sole',1.33,.9,1.07),None)
        part(foot,'Pad',(0,-.096,-.303),pad,(.282,.233,.052))
        for j in (-1,0,1):
            part(foot,'Toe',(j*.14,.11-.031*j*j,-.303+j*j*.014),pad,(.103,.14,.053),(0,0,-j*16))
    part('Bow','Knot',(0,0,-.063),0xFA3345,(.205,.246,.175))
    # Two tiny paper hearts lift from the squeeze, inside the runner's spot.
    for group in ('Heart','SmallHeart'):
        part(group,'Point',(0,-.024,0),0xFF3673,(.168,.168,.042),(0,0,45),False,True)
        for sign in (-1,1):
            part(group,'Lobe',(sign*.059,.035,0),0xFF3673,(.17,.17,.059),matte=False)
    return template
