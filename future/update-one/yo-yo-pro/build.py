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
# Unwrapped hips, spine pitch / roll, gaze, throwing arm, counter arm,
# knee compression, weight shift. The shoulder and wrist lead different
# beats. Keep the supporting foot under the body on the single turn.
KEYS=np.array([
# t     yaw lean roll gaze  lift bend reach    lift bend reach   knee weight
[0,      -8,  3,  5,  -8,    48,66,18,       19,58,  1,    6,   6],
[.18,    -3, -4,  2, -11,    55,76,14,       22,65, 11,   16,  -3],
[.43,    13, 10, 12,   4,    90,83,14,       42,45,-18,    2,   9],
[.68,    -6,-18,-15, -23,    54, 6,18,       69,13,-20,   43, -22],
[.86,    -9, -7,-10, -25,    83,12,17,       46,23,-13,   24, -11],
[1.07,   -5, -2, -4, -29,    87, 8,24,       17,72,  7,   12,  -6],
[1.26,   -2,-13, -9, -23,    63, 9,17,       30,68, 18,   36, -19],
[1.49,  -13,  7,  7,  -6,   111,30,19,       42,42,-14,    3,  12],
[1.67,  -10,  4,  4, -12,    91,24,23,       31,47,  4,   12,   3],
[1.96,   -5, -9,-10, -22,    71, 9,32,       28,71, 24,   32, -15],
[2.21,   -9, -3, -2, -14,    82,13,29,       39,61, 17,   20,  -4],
[2.52,    4,  9, 12,  13,    95,20,30,       77,11,-16,    4,  19],
[2.80,   13, -4,  6,   3,    81,26,44,       48,24,-20,   26,  12],
[3.02,    7,-12, -4, -17,    68,15,34,       26,58,  4,   40,  -9],
[3.32,   23,-11,-14, -18,    76,17,-6,       56,24, 57,   46, -17],
[3.54,   12,  2,-16, -11,   116, 8, 8,       44,16, 72,   19, -12],
[3.86,  -64,  5, -7,  -8,    96, 8,19,       82, 8,-14,    6,  -9],
[4.19, -182,  1,  7,  -5,    82,10, 4,       60,66, 25,    3,  -4],
[4.52, -295, -6,  9, -13,    86, 7, 4,       77,16,-23,    7,  -3],
[4.84, -364, -9, -9, -18,   112,13,10,       38,19, 37,   29, -13],
[5.03, -381,-19,-16, -12,    92, 5,31,       25, 9, 65,   52, -20],
[5.28, -371, -6, -7, -16,    78,19,23,       32,63, 20,   23,  -4],
[5.52, -358, -8, -5, -25,    69,11,28,       40,67, -5,   29, -10],
[5.81, -367,  3,  3,  -8,    81,16,34,       70,12, -7,   14,   9],
[6.04, -364,  8, 12,   6,    89,17,31,       86,12,-16,    3,  16],
[6.27, -348, -7,  7,  -3,    84,19,46,       53,22,  9,   28,  17],
[6.50, -356,-13, -8, -21,    66,19,42,       20,90, 24,   42, -10],
[6.78, -371,  6,  7,   7,    98,12,25,       69,23,-12,    4,  12],
[7.00, -355,  0,  5,  -3,    85,26,44,       64,22,-22,   20,   8],
[7.28, -352,-17,-10, -20,    61,10,25,       48,27,-18,   48, -17],
[7.46, -366,  5,  3,  -5,   102,30,19,       22,70,  3,    9,   7],
[7.66, -372, -3,  1,  -3,    86,55,31,       19,82, 12,   24,   5],
[7.86, -369,-10, -6,  -2,    64,71,25,       29,68, 36,   48, -10],
[8.12, -353,  9, 10,   7,   130,13, 5,       97,38,-12,    2,   6],
[8.38, -348,  6, 12,   9,   128,15, 8,       79,40, -9,    4,   5],
[8.64, -357, -6,  1,   4,   102,38,12,       34,58, 32,   45,   2],
[8.90, -368,  6,  6,   5,   120,25,11,       41,96, 39,    6,   9],
[9.23, -363,  3,  5,   4,   114,29, 8,       26,58,  0,   14,   5],
[9.58, -362,  7,  8,   9,   121,23,10,       30,64, -3,    6,   8],
[10.2, -362,  5,  7,   6,   117,25,10,       28,62, -1,    8,   7],
[11,   -362,  6,  7,   6,   119,23,10,       30,64, -2,    7,   7],
])
sample=PchipInterpolator(KEYS[:,0],KEYS[:,1:])
def turn(x=0,y=0,z=0):
    return Rotation.from_euler('XYZ',[x,y,z],degrees=True).as_matrix()

def beat(t,begin,end):
    return np.sin(np.pi*np.clip((t-begin)/(end-begin),0,1))**2

def pose(t):
    yaw,lean,tilt,look,a,b,c,d,e,f,knee,weight=sample(t)
    spin=beat(t,3.46,4.96)
    hop=np.clip((t-8.01)/.52,0,1)
    air=4*hop*(1-hop)
    # The chest starts the twist ahead of the hips and unwinds on landing.
    twist=sample(min(t+.065,11))[0]-yaw
    focus=1-np.clip((t-7.68)/.48,0,1)
    hips=turn(0,yaw)
    p={'LowerTorso':hips,'UpperTorso':turn(lean,twist,tilt),
       'Head':turn(look,22*focus+twist*.53,-tilt*.7)}
    flick=beat(t,.43,.83)+beat(t,1.28,1.68)+beat(t,7.22,7.67)
    for side,s,lift,bend,reach in [('Left',-1,a,b,c),('Right',1,d,e,f)]:
        # Shoulder sweep, elbow follow-through, last snap at the wrist.
        delay=sample(max(0,t-.045))
        p[side+'UpperArm']=turn(0,s*reach,s*lift)
        p[side+'LowerArm']=turn(.42*bend+.58*delay[5 if s<0 else 8])
        p[side+'Hand']=turn(-bend*.24-25*flick if s<0 else -bend*.18,0,s*(10 if s>0 else -6))
        up=spin if s==1 else 0
        tuck=air if s==1 else air*.25
        spread=5+5*min(1,knee/40)-4*spin
        p[side+'UpperLeg']=turn(knee*.50+up*44+tuck*47,0,s*spread)
        p[side+'LowerLeg']=turn(-knee-up*83-tuck*74)
        p[side+'Foot']=turn(knee*.50-up*9-tuck*11)
    sink=2*(1-np.cos(np.radians(knee*.5)))
    return p,hips@np.array([weight*.008,.006-sink+.45*air,0])+(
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
