"""Author the Studio-only R15 draft in the same 30 Hz pose format as emote_clips.lua."""
from pathlib import Path
from xml.etree import ElementTree as ET
import json
import numpy as np
from scipy.spatial.transform import Rotation, Slerp

HERE=Path(__file__).parent
BUTTON='''            { "End with Wind Me Up", function()
                Root:SetAttribute("DevFirstEmote",nil)
                Root:SetAttribute("DevRunnerUp",nil)
                Root:SetAttribute("WindUpOnce",true)
                round("endMatch")
            end, studio=true, close=true },
'''
PICK='''    if RunService:IsStudio() and game.PlaceId==0 and Root:GetAttribute("WindUpOnce") then
        Root:SetAttribute("WindUpOnce",nil)
        Cutscene.chosen[1]="WindMeUp"
    end
'''
def wire(module,patch):
    match='{ "Match", {\n'
    patch(module('DevTools'),match,match+BUTTON)
    choose='Cutscene.choose(winners, seed)\n'
    patch(module('WinnersCutscene'),choose,choose+PICK)

def turn(x=0,y=0,z=0):
    return Rotation.from_euler('XYZ',[x,y,z],degrees=True).as_matrix()

def point(x,y,z):
    # Local limb axis is -Y. Keep a stable twist at the salute.
    yaxis=-np.array([x,y,z],dtype=float)
    yaxis/=np.linalg.norm(yaxis)
    zaxis=np.cross([1,0,0],yaxis)
    zaxis/=np.linalg.norm(zaxis)
    return np.stack((np.cross(yaxis,zaxis),yaxis,zaxis),axis=1)

def blend(a,b,u):
    return Slerp([0,1],Rotation.from_matrix([a,b]))(u).as_matrix()

def ease(u):
    v=min(1,max(0,u))
    return v*v*(3-2*v)

# Long initial stall, then progressively shorter ratchets. Seconds from the spotlight.
CLICKS=[.50,1.16,1.66,2.06,2.39,2.66,2.88]
STEPS=[3.38,4.05,4.71,5.35,5.96,6.53]
def pose(t):
    pulse=sum(ease((t-c+.10)/.10)-ease((t-c)/.17) for c in CLICKS)
    snap=ease((t-3.12)/.16)
    recoil=snap-ease((t-3.28)/.16)
    salute=ease((t-7.32)/.29)
    salute_kick=salute-ease((t-7.61)/.13)
    twitch=ease((t-8.87)/.085)-ease((t-8.96)/.18)
    # Hand the weight to the supporting leg before each lift. Brake at the
    # top of the arc, then bring the boot down faster than it came up.
    shift=beat=stamp=0
    for i,c in enumerate(STEPS):
        u=(t-c)/((STEPS+[7.13])[i+1]-c)
        sign=1 if i%2==0 else -1
        shift+=sign*(ease((u+.14)/.38)-ease((u-.73)/.28))
        beat+=sign*(ease((u-.06)/.36)-ease((u-.54)/.31))
        stamp+=ease((u-.79)/.08)-ease((u-.87)/.17)
    lift=abs(beat)
    proud=ease((t-7.08)/.2)
    yaw=48-14*snap-12*salute+2.5*pulse
    lean=-28*(1-snap)+5*pulse+10*recoil+5*lift-4*stamp+4*salute
    hips=turn(0,yaw)
    chest=turn(lean,-9*beat+4*salute,-4*shift+1.8*pulse)
    head=turn(-28*(1-snap)+4*pulse+8*recoil+4*proud-5*twitch,-12-12*snap,-6*(1-snap)+3*salute)
    parts={'LowerTorso':hips,'UpperTorso':chest,'Head':head}
    for side,d in [('Right',1),('Left',-1)]:
        drive=max(0,d*beat)
        knee=13*drive+5*stamp+4*(1-snap)
        hip=72*drive+2*stamp+2*(1-snap)
        parts[side+'UpperLeg']=turn(hip,0,d*2*(1-proud))
        parts[side+'LowerLeg']=turn(-knee)
        parts[side+'Foot']=turn(knee-hip+44*drive)
        shoulder=turn(26*(1-snap)-11*recoil-64*d*beat-4*pulse,0,d*(5+6*snap+5*lift))
        elbow=turn(4+11*max(0,-d*beat))
        wrist=turn(-15*(1-snap))
        # The right palm stops at the temple. Left elbow juts out, fist on hip.
        if d==1:
            upper=point(.70,.08,-.78)
            lower=point(-.80,1.04,.04)
            hand=point(-.86,.65,.03)
            salute_arm=ease((t-7.28)/.34)
            if t>7.13:
                high=ease((t-7.13)/.25)
                shoulder=blend(shoulder,turn(50,0,61),high)
                elbow=blend(elbow,turn(37),high)
            upper=turn(6*salute_kick-5*twitch,0,5*salute_kick)@upper
        else:
            upper=point(-.74,-.74,.06)
            lower=point(.61,-.58,-.58)
            hand=point(.45,-.5,-.35)
            salute_arm=ease((t-7.06)/.31)
        if salute_arm>0:
            shoulder=blend(shoulder,upper,salute_arm)
            elbow=blend(elbow,upper.T@lower,salute_arm)
            wrist=blend(wrist,lower.T@hand,salute_arm)
        parts[side+'UpperArm']=shoulder
        parts[side+'LowerArm']=elbow
        parts[side+'Hand']=wrist
    return parts,hips@np.array([-.22*shift,0,0])

def insert(obj,kind,name):
    child=ET.SubElement(obj,'Item',{'class':kind})
    props=ET.SubElement(child,'Properties')
    ET.SubElement(props,'string',name='Name').text=name
    return child,props

def bake(name='WindMeUpClip',sample=pose,seconds=11):
    seq,props=insert(ET.Element('root'),'KeyframeSequence',name)
    ET.SubElement(props,'bool',name='Loop').text='false'
    ET.SubElement(props,'token',name='Priority').text='2'
    for frame in range(seconds*30+1):
        t=frame/30
        key,p=insert(seq,'Keyframe','Keyframe')
        ET.SubElement(p,'float',name='Time').text=f'{t:.7f}'
        joint,shift=sample(t)
        def add(parent,name):
            child,p=insert(parent,'Pose',name)
            cf=ET.SubElement(p,'CoordinateFrame',name='CFrame')
            pos=shift if name=='LowerTorso' else (0,0,0)
            for axis,v in zip('XYZ',pos):
                ET.SubElement(cf,axis).text=f'{v:.6g}'
            rot=joint.get(name,np.eye(3))
            for i in range(3):
                for j in range(3):
                    ET.SubElement(cf,f'R{i}{j}').text=f'{rot[i,j]:.7g}'
            ET.SubElement(p,'float',name='Weight').text='1'
            return child
        hips=add(add(key,'HumanoidRootPart'),'LowerTorso')
        trunk=add(hips,'UpperTorso')
        add(trunk,'Head')
        for side in ('Left','Right'):
            for parent,chain in [(hips,['UpperLeg','LowerLeg','Foot']),(trunk,['UpperArm','LowerArm','Hand'])]:
                for part in chain:
                    parent=add(parent,side+part)
    return seq

def brass(module):
    reg=json.loads((HERE.parent/'assets'/'registry.json').read_text())
    part,p=insert(module,'MeshPart','BrassKey')
    for name in ('Anchored','CanCollide','CanQuery','CanTouch','CastShadow'):
        ET.SubElement(p,'bool',name=name).text='true' if name=='Anchored' else 'false'
    ET.SubElement(ET.SubElement(p,'Content',name='MeshContent'),'uri').text='rbxassetid://'+reg['meshes']['Rex/Key']
    for name in ['InitialSize','size']:
        v=ET.SubElement(p,'Vector3',name=name)
        for axis,length in zip('XYZ',[102,57,23]):
            ET.SubElement(v,axis).text=str(length/50)

def install(root,client,named,add,module,patch):
    wire(module,patch)
    brass(add(named(client,'emotes','Folder'),'ModuleScript','WindMeUp',(HERE/'WindMeUp.luau').read_text('utf8')))
    assets=named(root,'Assets','Folder')
    assert not any(c.findtext('Properties/string[@name="Name"]')=='WindMeUpClip' for c in assets)
    assets.append(bake())
