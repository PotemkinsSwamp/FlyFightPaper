"""The one-turn, left-hand podium throw for the local Toybox trial."""
from pathlib import Path
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.spatial.transform import Rotation

HERE=Path(__file__).parent
BUTTON='''            { "End with Yo-Yo Pro", function()
                Root:SetAttribute("DevFirstEmote",nil)
                Root:SetAttribute("DevRunnerUp",nil)
                Root:SetAttribute("YoYoOnce",true)
                round("endMatch")
            end, studio=true, close=true },
'''
PICK='''    if RunService:IsStudio() and game.PlaceId==0 and Root:GetAttribute("YoYoOnce") then
        Root:SetAttribute("YoYoOnce",nil)
        Cutscene.chosen[1]="YoYoPro"
    end
'''
# Wind up, cast, let the toy sleep, tug, sweep in front, pivot back to
# the crowd, snap it home. Angles in degrees. Use unwrapped yaw.
# t    hips   lean tilt look  left raise,bend,reach  right raise,bend,reach   knees weight
KEYS=np.array([
[0,      -7,  1,   0, -11,    42,64,12,     20,45,  6,   2,  0],
[.54,    -9, -6,  -4, -15,    57,75, 8,     18,58, 10,   2, -1],
[1.02,    6,  7,   6,  -6,    77,67,22,     30,55,-12,   6,  7],
[1.28,    0,-10,  -3, -28,    62, 9,19,     40,30,-16,  15, -9],
[1.76,   -7, -2,  -5, -28,    79,12,10,     21,54,  4,   3, -8],
[2.16,   -6, -4,  -6, -30,    83, 9,12,     19,58,  4,   3, -7],
[2.65,   -2, -8,  -6, -27,    73, 7,11,     23,48,  4,  13,-10],
[2.91,   -9,  6,   5, -19,   106,28,14,     32,48,-12,   0,  5],
[3.25,   -4,  0,   2, -21,    81,10, 9,     28,50,  2,   6,  3],
[3.80,   16, -8, -10, -24,    74, 8,-9,     29,37, 39,  21,-12],
[4.16,   23, -4, -11, -25,    88, 7, 0,     30,28, 55,  22,-11],
[4.54,  -12,  2,  -9, -15,   118, 9,15,     26,13, 66,   7, -6],
[4.95, -113,  2,  -2,  -6,   102, 6,13,     59,14, 10,   2,  4],
[5.46, -234, -3,   5, -11,    83, 8, 7,     70,15, -6,   4,  7],
[5.94, -337, -6,  -6, -17,    95, 7, 3,     40,26, 23,  12, -6],
[6.24, -374, -8, -10, -22,   108,12,12,     19,20, 62,  21,-14],
[6.62, -367, -5,  -4, -27,    75, 9,18,     29,54,  4,  11, -7],
[6.95, -359,-11,  -4, -26,    62,13,21,     35,46,-12,  20, -5],
[7.17, -370,  5,   5,  -8,    99,30,18,     31,54, -7,   2,  8],
[7.53, -369,  0,   0,  -9,    85,53,18,     24,65,  8,   9,  4],
[7.88, -359,  8,   6,   6,   124,19,10,     35,51, 12,   0,  4],
[8.20, -361,  5,   4,   6,   116,26,11,     29,48, 10,   3,  4],
[8.69, -363,  6,   4,  10,   118,22,10,     51,86,  9,   1,  4],
[9.10, -360,  3,   5,   4,   116,24, 8,     30,45,  8,   4,  3],
[10.0, -362,  6,   4,   6,   119,22, 9,     33,49,  8,   1,  4],
[11,   -362,  5,   4,   6,   117,24, 9,     32,48,  8,   1,  4],
])
sample=PchipInterpolator(KEYS[:,0],KEYS[:,1:])
def turn(x=0,y=0,z=0):
    return Rotation.from_euler('XYZ',[x,y,z],degrees=True).as_matrix()

def pose(t):
    yaw,lean,tilt,look,a,b,c,d,e,f,knee,weight=sample(t)
    spin=np.sin(np.pi*np.clip((t-4.25)/1.84,0,1))**2
    hips=turn(0,yaw)
    p={'LowerTorso':hips,'UpperTorso':turn(lean,-spin*17,tilt),
       'Head':turn(look,24+spin*5 if t<7.17 else 24-min(1,(t-7.17)*2)*22,-tilt*.8)}
    for side,s,raise_arm,bend,reach in [('Left',-1,a,b,c),('Right',1,d,e,f)]:
        # Point the upper arm out first and swing forward about the vertical.
        # Flex the free elbow and keep the throwing wrist clear of the hip.
        p[side+'UpperArm']=turn(0,s*reach,s*raise_arm)
        p[side+'LowerArm']=turn(bend)
        p[side+'Hand']=turn(-bend*.21,0,s*(6 if s==1 else -9))
        up=spin if s==1 else 0
        p[side+'UpperLeg']=turn(knee*.5+up*33,0,s*(5-3*spin))
        p[side+'LowerLeg']=turn(-knee-up*70)
        p[side+'Foot']=turn(knee*.5-up*9)
    # Pivot on the left leg. Let the book take the weight as the knees bend.
    return p,hips@np.array([weight*.008,.013-2*(1-np.cos(np.radians(knee*.5))),0])+(
        np.eye(3)-hips)@np.array([-.38*spin,0,0])

def install(root,client,named,add,module,patch,wind):
    match='{ "Match", {\n'
    patch(module('DevTools'),match,match+BUTTON)
    choose='Cutscene.choose(winners, seed)\n'
    patch(module('WinnersCutscene'),choose,choose+PICK)
    add(named(client,'emotes','Folder'),'ModuleScript','YoYoPro',(HERE/'YoYoPro.luau').read_text('utf8'))
    assets=named(root,'Assets','Folder')
    assert not any(c.findtext('Properties/string[@name="Name"]')=='YoYoProClip' for c in assets)
    assets.append(wind.bake('YoYoProClip',pose))
