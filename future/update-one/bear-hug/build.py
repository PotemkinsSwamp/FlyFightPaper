"""Seated Toybox emote and a cleaned, articulated Creator Store teddy."""
from pathlib import Path
import json
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.spatial.transform import Rotation, Slerp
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
# The hands draw the whole toy across the lap before the arms compress it.
# time, chest pitch / yaw / roll, head pitch / yaw / roll, draw, pressure
beats=np.array([
    [0,     -1,-10, -4, -19,-19,  4, .04, 0],
    [.36,    1,-13, -6, -16,-20,  3,   0, 0],
    [.78,    1, -4,  4, -12,-12,-12, .89,.13],
    [1.01,  -5, -2,  6, -12, -4,-19,   1,.89],
    [1.27,  -4, -2,  6, -10, -4,-17, .99,.81],
    [1.49,  -2,  0,  4,   0, 16, -6, .90,.20],
    [1.95,   1, -1, 11,  10, 59,  4, .08, 0],
    [2.22,   1, -2, 14,  18, 68,  2,   0, 0],
    [2.92,   2, -2, 14,  16, 68,  1,   0, 0],
    [3.23,   0, -1, 12,  12, 55,  1,   0, 0],
    [3.56,  -3, -4, -1, -12,-14,  2,   0, 0],
    [3.82,  -1,-12, -6, -16,-21,  4,   0, 0],
    [4.22,   0, -3,  5, -11,-10,-12, .93,.10],
    [4.45,  -6, -1,  7, -12, -5,-22,   1, 1],
    [4.68,  -4, -1,  6, -11, -6,-19,   1,.88],
    [5.36,  -5, -1,  7, -12, -5,-21,   1,.94],
    [5.68,  -2, -3,  4, -14,-10,-13, .96,.18],
    [6.32,   0,-12, -4, -18,-16,  3, .05, 0],
    [6.98,  -1,-13, -5, -17,-18,  4,   0, 0],
    [7.44,   0, -4,  4, -13,-10,-10, .89,.09],
    [7.76,  -4, -2,  6, -11, -6,-18,   1,.84],
    [8.84,  -3, -1,  5, -13, -6,-16,  1,.69],
    [9.25,  -1, -3,  3, -13,-10,-11, .91,.11],
    [9.91,   0,-10, -3, -18,-17,  4, .11, 0],
    [10.68, -1,-11, -4, -15,-17,  4, .08, 0],
    [11.4,   0, -3,  4, -12, -9,-10, .92,.16],
    [11.8,  -4, -2,  6, -10, -5,-18,   1,.80],
    [14,    -3, -1,  5, -11, -6,-15,   1,.59]])
sample=PchipInterpolator(beats[:,0],beats[:,1:])
def turn(x=0,y=0,z=0):
    return Rotation.from_euler("XYZ",[x,y,z],degrees=True).as_matrix()

def pose(t,side=1):
    lean,yaw,roll,pitch,look,cock,draw,hug=sample(t)
    p={k:turn(*v) for k,v in seat.items()}
    p["UpperTorso"]=p["LowerTorso"].T@turn(lean+.6*np.sin(3*t),yaw*side,roll*side)
    # Aim in the seat frame. Turning a neck on the tilted torso alone
    # points the nose down at the winner's books.
    lean_in=np.clip((look-12)/32,0,1)
    p["Head"]=turn(pitch,look*side,cock*side*.83)
    if lean_in:
        torso=p['LowerTorso']@p['UpperTorso']
        aim=torso.T@turn(0,side*(yaw+look))@turn(pitch,0,side*(cock+.5*roll))
        endpoints=Rotation.from_matrix([p["Head"],aim])
        p['Head']=Slerp([0,1],endpoints)(lean_in**2*(3-2*lean_in)).as_matrix()
    for limb,s in [('Left',-1),('Right',1)]:
        p[limb+"UpperArm"]=turn(38+10*draw,s*26,s*20)
        p[limb+"LowerArm"]=turn(49+17*hug,0,-s*28)
        p[limb+"Hand"]=turn(-6,0,0)
    return p,np.zeros(3)

def clips(wind):
    return [wind.bake("BearHugClip",pose,14),wind.bake("BearHugRightClip",lambda t:pose(t,-1),14)]

def body():
    # Bake the two channels from the pilot timeline for the arm solver.
    text=(HERE/'BearHug.luau').read_text('utf8')
    for i,key in [(-2,'DRAW_CURVE'),(-1,'HUG_CURVE')]:
        values=','.join(str(round(float(sample(t/30)[i]),4)) for t in range(421))
        text=text.replace(key,'{'+values+'}')
    return text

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
        part('Face',eye,(s*.29,.102,-.518),ink,scaled(eye,.59,.7,.52),matte=False)
        part('Face','Gleam',(s*.29-.022,.133,-.581),0xFFFFF0,(.041,.041,.021),matte=False)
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
