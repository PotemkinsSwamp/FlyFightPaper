"""Connect approved Cursed Plush audio in the Update 1 vault."""
from pathlib import Path
import hashlib
import json
import wave

folder=Path(__file__).resolve().parent

def install(module,patch):
    def edit(name,anchor,value):
        patch(module(name),anchor,value)
    def after(name,anchor,value):
        edit(name,anchor,anchor+'\n'+value)
    rows=json.loads((folder.parents[3]/'config/catalog.json').read_text())['weapons']
    # Match the UFO shot in Studio before ownShot applies the class and zap gains.
    peaks=dict(pellet=324,popper=253,staple=235,thumbtack=265,spitball=350,
               rubber=313,paperclip=364,crayon=342,eraser=271,pencil=339)
    levels={w['id']:round(.52*106/peaks[w['id']],3) for w in rows}
    levels.update(flight=.12,wake=.28)
    approved=json.loads((folder.parents[1]/'assets/registry.json').read_text())['audio']
    clips=[]
    for k,level in levels.items():
        source=folder/(k+'.wav')
        record=approved['CursedPlush/'+source.name]
        if (not record['id'].isdigit() or
                hashlib.sha256(source.read_bytes()).hexdigest()!=record['sha256']):
            raise ValueError(f'Check approval and audio ID for {source.name}')
        asset=record['id']
        with wave.open(str(source)) as fp:
            seconds=fp.getnframes()/fp.getframerate()
        clips.append(f' plush_{k}={{{asset},1,{level},{seconds+.02:.3f},plain=true}},')
    after('Audio','local definitions={','\n'.join(clips))
    # Keep each burst moving. The weapon preview and live shots share ownShot.
    anchor='local function ownShot(own,weapon,position,reach)'
    edit('Audio',anchor,'''local plushNotes={1,1.06,.965,1.02,.95,1.04}
local plushTurns={plush_pellet=0,plush_rubber=0,plush_staple=0,plush_thumbtack=0}
''' + anchor)
    after('Audio',' local deep=if definitions[own].plain then nil else Audio.deep[Class[weapon]]',''' local step=plushTurns[own]
 if step then
  step=step%#plushNotes+1
  plushTurns[own]=step
  deep=plushNotes[step]
 end''')
    after('Audio','function Audio.shot(weapon,plane,position,reach)',''' if plane and plane:GetAttribute("Skin")=="toybox_cursed_plush" and definitions["plush_"..weapon] then
  return ownShot("plush_"..weapon,weapon,position,reach)
 end''')
    after('Audio','function Audio.flight(part,weapon)',' local voice=part:GetAttribute("Spectral") and definitions.plush_flight or definitions.flight')
    edit('Audio','  local definition=definitions.flight\n','  local definition=voice\n')
    edit('Audio','sound.Volume=definitions.flight[3]*','sound.Volume=voice[3]*')
    after('DevTools','local noobGuns, noobTurn = require(Root.Generated.Catalog).weapons, 1','\tlocal plushTurn=1')
    after('DevTools','{ "Sound", {','''            { function() return "Plush: "..noobGuns[plushTurn].name end, function()
                local gun=noobGuns[plushTurn]
                plushTurn=plushTurn%#noobGuns+1
                task.spawn(require(script.Parent.Audio).hold,"plush_"..gun.id,gun.id,1)
            end, studio=true },
            { "Hear all ten Plush guns", function()
                task.spawn(function()
                    local audio=require(script.Parent.Audio)
                    for _,gun in noobGuns do
                        if not audio.hold("plush_"..gun.id,gun.id,1) then return end
                        task.wait(.45)
                    end
                    audio.play("plush_wake")
                end)
            end, studio=true },''')
    # The preview and actual combo share this one-shot. Retriggers extend the
    # existing animation without stacking the opening laugh.
    edit('SkinShapes','if signal>s.seen then s.seen=signal s.lick=nil s.nextLick=now+12 end','''if signal>s.seen then
            if t>=0 and t<.65 and (s.seen<=0 or signal-s.seen>=10) then
                local player=game.Players.LocalPlayer
                local localPilot=model.Name==tostring(player.UserId)
                local position=not localPilot and s.root.Position or nil
                if localPilot or (workspace.CurrentCamera and (workspace.CurrentCamera.CFrame.Position-s.root.Position).Magnitude<150) then
                    require(script.Parent.Audio).play("plush_wake",position,150)
                end
            end
            s.seen=signal s.lick=nil s.nextLick=now+12
        end''')

    def fx(anchor,replacement):
        edit('CombatEffects',anchor,replacement)
    fx('shot.part.Streak.Enabled=false;shot.part.Parent=nil;', '''shot.part.Streak.Enabled=false
  if shot.part:GetAttribute("Spectral") then
   shot.part.Wisp.Enabled=false
   shot.part.StreakStart.ThreadLight.Enabled=false
   shot.part.StreakStart.ThreadLight:Clear()
   local flight=shot.part:FindFirstChild("Flight")
   if flight then flight:Stop() end
  end
  shot.part.Parent=nil;''')
    fx('if themed then FireShot.smoke(event.position,.7,themed) end','''if themed then FireShot.smoke(event.position,.7,themed)
   elseif event.kind=="hit" then
    local pilot=workspace.Planes:FindFirstChild(tostring(event.owner))
    if pilot and pilot:GetAttribute("Skin")=="toybox_cursed_plush" then Ghost.pop(event.position,event.weapon) end
   end''')
    fx('if shot and event.wall and not (shot.fire and FireShot.smoke(event.position,shot.fire.size,shot.fire.kind)) then burst(event.position,2,2,.8) end','''if shot and event.wall then
     if shot.part:GetAttribute("Spectral") then Ghost.pop(event.position,shot.weapon)
     elseif not (shot.fire and FireShot.smoke(event.position,shot.fire.size,shot.fire.kind)) then burst(event.position,2,2,.8) end
    end''')
    fx('task.delay(hitAfter,function() if not (themed and FireShot.smoke(wallAt,math.max(2*(weapon.projectile_radius or .3),.5),themed)) then burst(wallAt,2,2,.8) end end)','''local plush=plane:GetAttribute("Skin")=="toybox_cursed_plush"
    task.delay(hitAfter,function()
     if plush then Ghost.pop(wallAt,weapon.id)
     elseif not (themed and FireShot.smoke(wallAt,math.max(2*(weapon.projectile_radius or .3),.5),themed)) then burst(wallAt,2,2,.8) end
    end)''')
    fx('active[id]={fire=fire,part=part,length=length','active[id]={weapon=weapon,fire=fire,part=part,length=length')
