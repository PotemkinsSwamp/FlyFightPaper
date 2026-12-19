"""Mirrored runner-up yo-yo routine for the local Toybox trial."""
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
        Cutscene.chosen[2],Cutscene.chosen[3]="YoYoPro","YoYoPro"
    end
'''
# Left-handed on the right of the screen. The head follows the toy,
# checks for an audience, glances at the winner and ducks back down.
# time   lean tilt  chin look cock  shoulder elbow forward wrist   off arm  knee
KEYS=np.array([
[0,      -3,-2,  -19,26, 1,    17,43,20,  6,    9,24, 7],
[.30,     1, 0,  -14,27, 2,    21,55,24, 12,    9,23, 5],
[.44,    -2,-2,  -22,28, 2,    22,29,18, -3,   10,21, 8],
[.60,    -5,-4,  -30,26, 3,    22, 7,12,-18,   11,17,12],
[.85,    -4,-3,  -29,24, 2,    25,12,12, -7,   10,19, 9],
[1.00,   -5,-4,  -31,23, 2,    21,10,14,-13,   11,18,11],
[1.14,    0, 0,  -23,24, 1,    26,32,18, 10,    9,21, 6],
[1.34,   -2,-2,  -18,26, 0,    19,32,21,  1,    8,23, 8],
[1.52,   -2,-2,  -17,26, 1,    16,42,17,  5,    8,24, 7],
# A single short forward pass. The elbow winds back before the flick.
[1.75,    3, 2,  -14,30, 3,    20,39,-7, 14,    9,29, 6],
[1.92,   -2,-2,  -17,25, 1,    23,20,21, -4,   11,21, 9],
[2.08,   -6,-4,  -18,19, 0,    25,14,37,-20,   14,15,14],
[2.28,   -5,-3,  -25,23, 2,    25,19,28,-10,   12,16,11],
[2.45,   -5,-4,  -29,26, 3,    21,12,21,-14,   11,17,12],
[2.59,    0, 0,  -20,26, 1,    27,34,26, 12,    8,22, 6],
[2.78,   -3,-2,  -17,25, 2,    18,35,24,  2,    9,24,10],
[2.92,   -2,-2,  -18,27, 0,    16,41,24,  6,    8,25, 8],
# Did you see that? Hold the catch. Wait for applause that never comes.
[3.14,    3, 2,   11,-16,-9,    17,40,21,  6,    7,23, 4],
[3.27,    2, 1,    6,-15,-8,    16,36,19,  5,    7,24, 5],
[3.65,    2, 1,    6,-15,-7,    16,35,18,  4,    7,24, 5],
[3.82,    0, 3,    1,-41,3,    15,34,19,  3,    7,22, 7],
[4.03,   -1, 2,   -3,-38,4,    14,33,20,  2,    7,24, 8],
[4.24,   -9,-2,  -25,16, 8,    12,43,22,  6,    6,39,15],
[4.51,   -6,-3,  -22,25, 6,    14,44,24,  4,    7,28,10],
[4.82,   -3,-2,  -19,26, 1,    17,43,20,  6,    9,24, 7],
])
sample=PchipInterpolator(KEYS[:,0],KEYS[:,1:])
def turn(x=0,y=0,z=0):
    return Rotation.from_euler('XYZ',[x,y,z],degrees=True).as_matrix()

# Reuse the first drop quietly, with a different pause between catches.
def pose(t):
    beat=t
    if t>=4.82:
        beat=0
        for start in (4.95,7.14,9.15):
            if start<=t<start+1.52:
                beat=t-start
    lean,tilt,chin,look,cock,a,b,c,wrist,d,e,knee=sample(beat)
    # Keep the last catch in hand while the camera leaves the runners.
    settle=np.clip((t-10.67)/.45,0,1)
    b-=settle*(9+3*np.sin(t*5))
    c-=settle*4
    wrist+=settle*6*np.sin(t*5)
    breath=np.sin(t*3.8)
    hips=turn(0,3)
    p={'LowerTorso':hips,'UpperTorso':turn(lean+.65*breath,0,tilt),
       'Head':turn(chin,look,cock),
       'LeftUpperArm':turn(c,-4,-a*.54),'LeftLowerArm':turn(.9*b,0,-.38*b),
       'LeftHand':turn(-6,4,-wrist),'RightUpperArm':turn(-5,0,d),
       'RightLowerArm':turn(e+2*breath),'RightHand':turn(-4,0,4)}
    for side,s in [('Left',-1),('Right',1)]:
        p[side+'UpperLeg']=turn(knee*.5,0,s*5)
        p[side+'LowerLeg']=turn(-knee)
        p[side+'Foot']=turn(knee*.5)
    sink=2*(1-np.cos(np.radians(knee*.5)))
    return p,np.array([tilt*.009,.006-sink+.005*breath,0])

def right_pose(t):
    joints,shift=pose(t)
    flip=np.diag([-1,1,1])
    mirrored={}
    for name,matrix in joints.items():
        if name.startswith('Left'):
            name='Right'+name[4:]
        elif name.startswith('Right'):
            name='Left'+name[5:]
        mirrored[name]=flip@matrix@flip
    return mirrored,flip@shift

def clips(wind):
    return [wind.bake('YoYoProClip',pose,13),wind.bake('YoYoProRightClip',right_pose,13)]

def install(root,client,named,add,module,patch,wind):
    match='{ "Match", {\n'
    patch(module('DevTools'),match,match+BUTTON)
    choose='Cutscene.choose(winners, seed)\n'
    patch(module('WinnersCutscene'),choose,choose+PICK)
    add(named(client,'emotes','Folder'),'ModuleScript','YoYoPro',(HERE/'YoYoPro.luau').read_text('utf8'))
    assets=named(root,'Assets','Folder')
    for clip in clips(wind):
        name=clip.findtext('Properties/string[@name="Name"]')
        assert not any(c.findtext('Properties/string[@name="Name"]')==name for c in assets)
        assets.append(clip)
