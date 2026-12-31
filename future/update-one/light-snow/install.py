"""Install display changes only. The server hazards, clocks, and powder grid stay unchanged."""
from pathlib import Path
import json

HERE=Path(__file__).resolve().parent
SNOW={'starter/SnowStudy','trial/GiantMotion','trial/IceDisplay','trial/BlowingSnow','client/PlaneLooks'}


def adapt(name,text):
    if name not in SNOW or '-- Snow display budget' in text:
        return text
    def change(old,new):
        nonlocal text
        assert text.count(old)==1,(name,old)
        text=text.replace(old,new)
    def code(file):
        return (HERE/(file+'.luau')).read_text(encoding='utf8')

    if name=='starter/SnowStudy':
        spec=json.loads((HERE/'layout.json').read_bytes())
        assert len(spec)==13 and sum(row.get("count",0) for row in spec.values())==408
        assert sorted(record['id'] for record in spec.values())==sorted(json.loads((HERE/'receipts.json').read_bytes()))
        change('local function decode(source)',code('Display').replace('SNOW_ASSETS',json.dumps(spec,separators=(',',':')))+'\nlocal function decode(source)')
        change('local drift=Vector3.new','local moveFlakes=flakes(flurry,source.Name)\n            local drift=Vector3.new')
        change('flurry.CFrame=offset+drift+Vector3.new(12*math.sin(phase*.017),922-drop,9*math.cos(phase*.021))',
               'moveFlakes(offset+drift+Vector3.new(12*math.sin(phase*.017),922-drop,9*math.cos(phase*.021)))')
        change('tint.Parent=game:GetService("Lighting")','''snowCells()
resetSnow()
root:GetAttributeChangedSignal("Quality"):Connect(resetSnow)
root:GetAttributeChangedSignal("RoomTrip"):Connect(resetSnow)
workspace:GetAttributeChangedSignal("ActiveRoom"):Connect(resetSnow)
tint.Parent=game:GetService("Lighting")''')
        change('for _,move in movers do move(t) end','refreshSnow(false)\n    for _,move in movers do move(t) end')
        change('folder:WaitForChild("IceCluster"),folder)','folder:WaitForChild("IceCluster"),folder,winter)')
        change('require(trial.GiantMotion)()','require(trial.GiantMotion)(winter)')

    elif name=='trial/GiantMotion':
        change('return function()\n\tlocal model=', 'return function(winter)\n\tlocal model=')
        change('local plan,flight,last=nil,nil,0',code('Giant')+'\n    local plan,flight,last=nil,nil,0')
        change('local dt=now-last','''setDistant(winter.low() and distance>(if distant then 500 else 575))
        local dt=now-last''')
        change('for _,move in face do move(head) end','''if distant then
            face[1](head)
            winter.assets.Head.CFrame=head*origin
            for _,b in brows do b[1].CFrame=head*b[2] end
        else
            for _,move in face do move(head) end
        end''')
        change('wave(Pose.scarf(rig,turn,now,Blizzard.current()))','''local sway=Pose.scarf(rig,turn,now,Blizzard.current())
        if distant then winter.assets.Tails.CFrame=sway*origin else wave(sway) end''')
        change('arm.ruler(delta)\n\t\t\tarm.mitten(delta)','''if distant then
                winter.assets[if side<0 then "Left" else "Right"].CFrame=delta*origin
                -- The spray emitter remains on the original palm.
                if active and active.kind=="throw" and side==active.side and now-active.at<=.46 then
                    arm.mitten(delta)
                end
            else
                arm.ruler(delta)
                arm.mitten(delta)
            end''')

    elif name=='trial/IceDisplay':
        change('return function(template,folder)','return function(template,folder,winter)')
        change('local routes,connection',code('Ice')+'\n    local routes,connection')
        change('for node,r in live do','''local camera=workspace.CurrentCamera
        local low=winter.assets.Ice and winter.low() and camera~=nil
        local check=not low or t>=checkAt
        if check then checkAt=t+.16 end
        local budget=6
        for node,r in live do''')
        change('if r.static and not release and epoch==r.epoch and broken==r.seenBroken and not r.heat then continue end',
               '''local still=r.static and not release and epoch and epoch==r.epoch and broken==r.seenBroken
            if r.far and (not low or not still) then
                setShape(r,false)
            elseif low and check and still then
                local want=(camera.CFrame.Position-r.top).Magnitude>(if r.far then 350 else 420)
                if not want or budget>0 and not r.far then
                    if want then budget-=1 end
                    setShape(r,want)
                end
            end
            if still and not r.heat then continue end''')
        change('if not epoch or scale<=0 or (r.heat and Frost.phase(r.heat,t-epoch)) then',
               '''if not epoch or scale<=0 or (r.heat and Frost.phase(r.heat,t-epoch)) then
                if r.far then setShape(r,false) end''')

    elif name=='trial/BlowingSnow':
        change('snow.Size=NumberSequence.new(width)','''local fullSize=NumberSequence.new(width)
    local farSize=NumberSequence.new(width*1.09)
    local thin=false
    snow.Size=fullSize''')
        change('local n=math.clamp(dt,0,.1)*power*density*380','''-- Preserve the close field and fine flakes. The broad crosswind
        -- overlaps both layers. Use fewer slightly wider streaks there only.
        local reduce=density<1 and name=="Crosswind"
        if thin~=reduce then
            thin=reduce
            snow.Size=if thin then farSize else fullSize
        end
        if reduce then density*=.74 end
        local n=math.clamp(dt,0,.1)*power*density*380''')
        change('local active=false','local active=false\n    local carry=0')
        change('far(eye.Position+forward*182,wind,power,dt)','''-- Group far emissions on faster frames only. Always clear on exit.
        carry+=dt
        if power==0 or carry>=1/30 or root:GetAttribute("Quality")~="Low" then
            far(eye.Position+forward*182,wind,power,carry)
            carry=0
        end''')

    elif name=='client/PlaneLooks':
        change('for _, part in model.Appearance:GetChildren() do','''local current=model:FindFirstChild("Appearance")
                for _, part in if current then current:GetChildren() else {} do''')
    return '-- Snow display budget\n'+text
