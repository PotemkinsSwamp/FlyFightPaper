"""Native R15 animation for the isolated Premium Stage 10 preview."""
from pathlib import Path
import numpy as np
from scipy.spatial.transform import Rotation

HERE=Path(__file__).parent
BUTTON='''            { "End with Robot Mode", function()
                Root:SetAttribute("DevFirstEmote",nil)
                Root:SetAttribute("DevRunnerUp",nil)
                Root:SetAttribute("RobotOnce",true)
                round("endMatch")
            end, studio=true, close=true },
'''
PICK='''    if RunService:IsStudio() and game.PlaceId==0 and Root:GetAttribute("RobotOnce") then
        Root:SetAttribute("RobotOnce",nil)
        Cutscene.chosen[1]="RobotMode"
    end
'''

# End time and duration, then knee bend, lean, roll, head pitch and yaw,
# arm lift, elbow bend, palms (right up = +1), sideways shift.
# Intervals between drives are true mechanical stops.
STOPS=[
    (0,   0,    99,-23,  0,-10,  0,  6, 10, 0,    0),
    (.46, .13,  99,-23,  0, -1, 13,  6, 10, 0,    0),
    (.83, .13,  99,-23,  0,  2,-13,  6, 10, 0,    0),
    (1.19,.22,  10,  0,  0,  2,  0, 22, 14, 0,    0),
    (1.53,.16,  10,  0,  0,  2,  0, 90,  0, 0,    0),
    (1.82,.14,  10,  0,  0,  2,  0, 90, 90, 1,    0),
    (2.13,.17,  17, -2, 14,  3,  7, 90, 90, 1,  .22),
    (2.72,.20,  12,  0,-14,  3, -7, 90, 90,-1, -.22),
    (3.32,.20,  17, -2, 14,  3,  7, 90, 90, 1,  .22),
    (3.64,.13,  38, -4, 14,  2,  7, 90, 90, 1,  .22),
    (3.94,.16,  10,  0,  0,  0,  0, 90, 90, 0,    0),
    (4.28,.15,  16, -1,-14,  2, -6, 90, 90,-1, -.22),
    (4.86,.17,  14, -2, 14,  2,  6, 90, 90, 1,  .22),
    (5.16,.16,  18, -3,-14,  3, -7, 90, 90,-1, -.22),
    (5.47,.14,  15, -2, 14,  2,  6, 90, 90, 1,  .22),
    (5.81,.19,  10,  0,  0,  0,  0, 90,  0, 0,    0),
    (6.16,.20,  42,-11,  0, -5,  0, 32, 10, 0,    0),
    (6.53,.20,  99,-23,  0,-10,  0,  6, 10, 0,    0),
    (7.04,.12,  99,-23,  0,  0, 11,  6, 10, 0,    0),
    (7.40,.24,  14,  0,-15,  2, -7, 90, 90,-1, -.22),
    (8.00,.18,  14, -1, 15,  3,  7, 90, 90, 1,  .22),
    (8.30,.16,  24, -4,  0,  1,  0, 90, 90, 0,    0),
    (8.64,.18,   5,  1,  0,  3,  0, 90, 90, 2,    0),
    (9.22,.15,   8,  0, -9,  4, -3, 90, 90,-1, -.14),
    (9.51,.12,   8,  0, -9,  4,  6, 90, 90,-1, -.14),
]
def turn(x=0,y=0,z=0):
    return Rotation.from_euler('XYZ',[x,y,z],degrees=True).as_matrix()

def channels(row):
    _,_,knee,lean,roll,nod,yaw,lift,bend,palms,shift=row
    return np.array([knee,lean,roll,nod,yaw,lift,bend,
                     -90*min(1,palms),90 if palms==2 else -90*palms,shift])

def pose(t):
    state=channels(STOPS[0])
    for row in STOPS[1:]:
        end,duration=row[:2]
        if t<=end-duration:
            break
        target=channels(row)
        if t>=end:
            state=target
            continue
        r=(t-end+duration)/duration
        state=state+(target-state)*(r*r*(3-2*r))
        break
    knee,lean,roll,nod,yaw,lift,bend,right,left,shift=state
    chest=turn(lean,0,roll)
    joints={'LowerTorso':np.eye(3),'UpperTorso':chest,'Head':turn(nod,yaw,roll*.15)}
    slump=np.clip((knee-44)/55,0,1)
    for side,s,twist in [('Right',1,right),('Left',-1,left)]:
        # Counter-roll at the shoulder. Keep the upper arms level across
        # the tilt, rotating the elbow hinge to point the fist up or down.
        joints[side+'UpperArm']=chest.T@turn(17*slump,0,s*(lift-11*slump))@turn(0,twist)
        joints[side+'LowerArm']=turn(bend)
        joints[side+'Hand']=turn(-.12*(90-lift))
        joints[side+'UpperLeg']=turn(0,-s*51*slump)@turn(knee*.5,0,s*(8+6*slump)-shift*24)
        joints[side+'LowerLeg']=turn(-knee)
        joints[side+'Foot']=(joints[side+'UpperLeg']@joints[side+'LowerLeg']).T
    sink=2*(1-np.cos(np.radians(knee*.5)))
    return joints,np.array([shift,-sink,0])

def drive():
    # Derive a small kick from every move, including the elbow-only ones.
    cues=[]
    for i,(a,b) in enumerate(zip(STOPS,STOPS[1:])):
        dk,dl,dr,dn,dy,da,db,_,_,dx=channels(b)-channels(a)
        z=dr*.86+dy*.35-11*dx
        x=(dl+dn)*.6-dk*.17+da*.04
        if abs(x)+abs(z)<8:
            z+=(-1 if i%2 else 1)*8
            x+=4
        cues.append((b[0],b[1],np.clip(x,-21,21),np.clip(z,-24,24)))
    return '{\n'+',\n'.join('    {%.2f,%.2f,%.2f,%.2f}'%row for row in cues)+'\n}'

def install(root,client,named,add,module,patch,wind):
    match='{ "Match", {\n'
    patch(module('DevTools'),match,match+BUTTON)
    choose='Cutscene.choose(winners, seed)\n'
    patch(module('WinnersCutscene'),choose,choose+PICK)
    add(named(client,'emotes','Folder'),'ModuleScript','RobotMode',(HERE/'RobotMode.luau').read_text('utf8').replace('ROBOT_DRIVES',drive()))
    assets=named(root,'Assets','Folder')
    assert not any(c.findtext('Properties/string[@name="Name"]')=='RobotModeClip' for c in assets)
    assets.append(wind.bake('RobotModeClip',pose))
