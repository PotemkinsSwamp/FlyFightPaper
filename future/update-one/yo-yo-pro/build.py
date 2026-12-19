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
# Three separate casts. The elbow closes as the toy seats in the palm.
# The player checks the catch, raises the wrist and then snaps downward.
# Keep the hand in front of the silhouette while the toy is wound in.
# t    yaw lean tilt gaze   shoulder elbow reach wrist   counter arm   knee shift
KEYS=np.array([
[0,    -8,  2,  2, -8,      44,42,19,  8,     17,46, 8,    6,  2],
[.27,  -4, -2, -2,-12,      43,44,19,  1,     16,51,11,   10, -3],
[.49,   6,  5,  5,  1,      56,57,14, 14,     25,41, 1,    4,  6],
[.61,   3,  2,  0, -6,      62,32,12, -4,     30,36,-4,   10,  2],
[.76,  -5, -9, -7,-23,      59, 6,14,-25,     39,23,-9,   26,-10],
[1.02, -5, -3, -3,-26,      74, 9,15,-11,     23,44, 0,   10, -5],
[1.30, -2, -8, -6,-25,      65, 5,16,-18,     17,55, 9,   21, -8],
[1.48, -6,  2,  1,-16,      79,15,13,  5,     26,41, 2,    6,  4],
[1.66, -6, -1,  0,-11,      69,13,15,-12,     22,42, 2,   12,  1],
[1.81, -8, -3, -3,-10,      49,34,17,  3,     17,56, 7,   18, -4],
[2.07, -7, -2, -2, -7,      48,39,16,  7,     16,57, 9,   14, -3],
[2.31,  5,  6,  7,  0,      56,56,13, 12,     30,40, 1,    3,  9],
[2.46,  1,  2,  1, -7,      65,31,13, -5,     37,35,-9,    9,  2],
[2.61, -6,-10, -8,-22,      59, 7,17,-27,     46,19,-9,   28,-11],
[2.90, -4, -4, -4,-24,      74, 7,14,-10,     32,38, 3,   16, -7],
[3.26, 19, -8,-11,-16,      73, 6,-5,-12,     49,19,53,   35,-13],
[3.55, 11,  2,-12,-12,      98, 9,10,  1,     43,14,66,   18,-10],
[3.89,-64,  3, -6, -6,      88, 7,15, -6,     69,10,-8,    5, -7],
[4.19,-178, 1,  5, -6,      78, 6, 4,-10,     51,45,22,    5, -4],
[4.52,-286,-4,  6,-11,      77, 6, 7,-10,     63,20,-9,    8, -3],
[4.86,-360,-7, -6,-14,      89,11,11, -3,     32,26,32,   21,-11],
[5.06,-374,-10,-9,-19,      78, 6,17,-10,     25,20,46,   33,-11],
[5.31,-363, -5,-4,-24,      62, 8,18,-15,     25,46,15,   20, -6],
[5.49,-368,  4, 3,-10,      82,14,12,  8,     36,28,-3,    4,  5],
[5.67,-366,  0, 1, -8,      69,13,13,-12,     24,37, 1,    9,  0],
[5.83,-365, -4,-3,-10,      47,33,19,  5,     17,55,11,   18, -4],
[6.04,-363, -2,-2, -6,      47,40,18,  6,     19,58, 8,   14, -4],
[6.26,-354,  5, 6,  0,      59,53,10, 15,     38,34,-5,    3,  8],
[6.40,-358,  1, 1, -9,      65,28,12, -7,     39,31,-6,   10,  1],
[6.54,-365,-10,-8,-21,      57, 7,12,-26,     47,21,-9,   27,-11],
[6.82,-366, -4,-4,-27,      78, 7,14,-10,     26,44, 1,    9, -5],
[7.17,-361,-10,-7,-23,      63, 6,15,-13,     20,52, 6,   25,-10],
[7.36,-366,  6, 3,-12,      84,16,13,  5,     35,27,-3,    4,  5],
[7.55,-364,  1, 1, -7,      73,13,12,-12,     23,38, 3,   12,  0],
[7.73,-367, -5,-4, -9,      47,34,18,  4,     20,58, 8,   23, -6],
[7.95,-367, -3,-3, -7,      45,39,19,  7,     19,61,11,   18, -5],
[8.28,-354,  6, 7,  6,      89,32,10, -6,     43,68, 7,    2,  6],
[8.51,-357,  2, 3,  1,      78,29,14, -8,     28,52, 9,   14,  3],
[8.90,-362,  5, 6,  4,      81,32,11, -6,     35,78,15,    6,  6],
[9.38,-362,  4, 4,  3,      80,30,12, -5,     24,53, 1,    9,  6],
[10.1,-362,  5, 4,  6,      82,31,11, -6,     26,56, 1,    7,  6],
[11,  -362,  4, 4,  5,      81,31,12, -6,     25,54, 1,    8,  6],
])
sample=PchipInterpolator(KEYS[:,0],KEYS[:,1:])
def turn(x=0,y=0,z=0):
    return Rotation.from_euler('XYZ',[x,y,z],degrees=True).as_matrix()

def beat(t,begin,end):
    return np.sin(np.pi*np.clip((t-begin)/(end-begin),0,1))**2

def pose(t):
    yaw,lean,tilt,look,a,b,c,wrist,d,e,f,knee,weight=sample(t)
    spin=beat(t,3.51,4.96)
    # The chest starts the twist ahead of the hips and unwinds on landing.
    twist=sample(min(t+.065,11))[0]-yaw
    focus=1-np.clip((t-7.68)/.48,0,1)
    hips=turn(0,yaw)
    p={'LowerTorso':hips,'UpperTorso':turn(lean,twist,tilt),
       'Head':turn(look,22*focus+twist*.53,-tilt*.7)}
    p['LeftUpperArm']=turn(0,-c,-a)
    p['LeftLowerArm']=turn(10+b*.16,0,-b)
    p['LeftHand']=turn(-8,4,-wrist)
    p['RightUpperArm']=turn(0,f,d)
    p['RightLowerArm']=turn(sample(max(0,t-.04))[9])
    p['RightHand']=turn(-e*.18,0,6)
    for side,s in [('Left',-1),('Right',1)]:
        up=spin if s==1 else 0
        spread=5+4*min(1,knee/40)-4*spin
        p[side+'UpperLeg']=turn(knee*.50+up*38,0,s*spread)
        p[side+'LowerLeg']=turn(-knee-up*77)
        p[side+'Foot']=turn(knee*.50-up*9)
    sink=2*(1-np.cos(np.radians(knee*.5)))
    return p,hips@np.array([weight*.008,.006-sink,0])+(
        np.eye(3)-hips)@np.array([-.41*spin,0,0])

def install(root,client,named,add,module,patch,wind):
    match='{ "Match", {\n'
    patch(module('DevTools'),match,match+BUTTON)
    choose='Cutscene.choose(winners, seed)\n'
    patch(module('WinnersCutscene'),choose,choose+PICK)
    add(named(client,'emotes','Folder'),'ModuleScript','YoYoPro',(HERE/'YoYoPro.luau').read_text('utf8'))
    assets=named(root,'Assets','Folder')
    assert not any(c.findtext('Properties/string[@name="Name"]')=='YoYoProClip' for c in assets)
    assets.append(wind.bake('YoYoProClip',pose))
