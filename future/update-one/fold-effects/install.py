"""Install the fold presentation in the isolated ThreeMaps composition."""
import json
from pathlib import Path

def install(module,patch):
    folder=Path(__file__).resolve().parent
    assets=json.loads((folder.parent/'assets/registry.json').read_text())
    def change(name,anchor,new):
        patch(module(name),anchor,new)
    def before(name,anchor,code):
        change(name,anchor,code+'\n'+anchor)
    def after(name,anchor,code):
        change(name,anchor,anchor+'\n'+code)

    # Resolve after credit, independently of the camera and any client prediction.
    before('RoundRuntime',' combat.onDeath=function(victim,cause,killer,assists,history,damage,total,finisher,far)', ''' local passRules=require(Root.Trial.FlightPass)
 combat.foldFor=function(actor)
  if not actor then return "classic" end
  if actor.kind=="bot" then
   -- Give normal opponents a loadout too. Never override a player's selection.
   local trial=game.PlaceId==0 and Run:IsStudio() and Root:GetAttribute("StudioBotBurst")~=false
   return (actor.testBurst or trial) and "toybox_stuffing_burst" or "classic"
  end
  return passRules.foldEffect(self.profiles:view(actor.player),actor.player:GetAttribute("DevAll"))
 end''')
    before('CombatService',' if self.onDeath then self.onDeath(p,cause,killer,assists,info and info.history or {},damage,total,finisher,far) end',''' local effect="classic"
 if self.foldFor and not p.practice and not self.flight.tutorialRoom and cause~="fresh" and cause~="vacancy" and cause~="round_end" and how.kind~="left" then
  local actor=p
  if killer and killer~=p.id then actor=self.flight.byId[killer] end
  effect=self.foldFor(actor)
 end
 p.model:SetAttribute("FoldFinish",effect)''')
    change('CombatService','{kind="death",victim=p.name,victimId=p.id,','{kind="death",foldEffect=effect,victim=p.name,victimId=p.id,')
    before('FlightService',' p.model:SetAttribute("DeathCause",cause or "collision");p.model:SetAttribute("State","DESTROYED");p.model:SetAttribute("Health",0);p.how=how;p.model:SetAttribute("Message",Lines.death(how,"you"))',' p.model:SetAttribute("FoldFinish",nil)')

    change('CombatService','owner=attacker.id,target=target.id,damage=actual,position=position or target.body.Position,weapon=weaponId}',
           'owner=attacker.id,target=target.id,foldEffect=target.model:GetAttribute("FoldFinish"),damage=actual,position=position or target.body.Position,weapon=weaponId}')
    change('CombatEffects','if not PlushFill.burst(event.target','if event.foldEffect~="toybox_stuffing_burst" and not PlushFill.burst(event.target')
    src=(folder/'StuffingBurst.luau').read_text()
    src=src.replace('BUTTON_MESH','rbxassetid://'+assets['meshes']['LooseThreads/Button'])
    src=src.replace('BUTTON_FINISHES',','.join('"rbxassetid://'+assets['images'][f'LooseThreads/Polish{i}.png']['id']+'"' for i in range(1,4)))
    before('PlaneDeaths','function Stuffing.isPlush(model)','function Stuffing.tuft() return template end')
    before('PlaneDeaths','local function play(model, cause)','local Burst=(function()\n'+src+'\nend)()')
    before('PlaneDeaths','\tlocal parts, rider = pieces(model), {}','''    local root=centreOf(model)
    if model:GetAttribute("FoldFinish")=="toybox_stuffing_burst" then
        local camera=workspace.CurrentCamera
        if not camera or (root.Position-camera.CFrame.Position).Magnitude<460 or model.Name==tostring(game.Players.LocalPlayer.UserId) then
            remains[model]=root.Position
            Burst.start(model,root,pieces(model),folder,Deaths.Stuffing.tuft())
            return
        end
    end''')
    # Only arrest the local flight until the server confirms credit. Never show two finishes.
    change('PlaneDeaths','\tplay(model, "collision")','\tstarted[model]=os.clock()')
    after('PlaneDeaths','\tlocal balls, sums = {}, {}','    Burst.step(now)')
    change('PlaneDeaths','\t\t\tif model:GetAttribute("State") == "DESTROYED" and not started[model] and model.Parent == planes then play(model, model:GetAttribute("DeathCause")) end','''            if model:GetAttribute("State")~="DESTROYED" or model.Parent~=planes then return end
            predicted[model]=nil
            local deadline=os.clock()+.18
            while not model:GetAttribute("FoldFinish") and os.clock()<deadline and model.Parent==planes do
                RunService.Heartbeat:Wait()
            end
            if model.Parent==planes and model:GetAttribute("State")=="DESTROYED" then
                play(model,model:GetAttribute("DeathCause"))
            end''')
    after('PlaneDeaths','\tlocal function watch(model)','''        if model.Name==tostring(game.Players.LocalPlayer.UserId) then Burst.prepare() end''')
    # Time from first visible frame, not server timestamp. Keep the original camera clock for classic.
    change('FoldCam','function FoldCam.show(folder, who, mine, weapon)','function FoldCam.show(folder, who, mine, weapon, effect)')
    change('FoldCam','shot = { folder = folder, who = who, mine = mine, weapon = weapon, began =','shot = { effect = effect, folder = folder, who = who, mine = mine, weapon = weapon, began =')
    change('FoldCam','mine, event.how and event.how.weapon)','mine, event.how and event.how.weapon, event.foldEffect)')
    change('FoldCam','if t < WAIT then return end','''if not shot.delay then
            if mine and shot.effect=="toybox_stuffing_burst" then
                local start=mine:GetAttribute("FoldVisualStart")
                if not mine:GetAttribute("FoldVisualDone") and t<3.2 and (not start or os.clock()-start<3) then return end
                shot.delay=t
                mine:SetAttribute("FoldCamStarted",os.clock())
            else
                shot.delay=WAIT
            end
        end
        if t<shot.delay then return end''')
    change('FoldCam','local ride = t - WAIT - shot.whip','local ride = t - shot.delay - shot.whip')
    for token in ['local w = (t - WAIT) / shot.whip','local sharp = math.clamp((t - WAIT) / shot.whip, 0, 1)']:
        change('FoldCam',token,token.replace('WAIT','shot.delay'))
    after('MatchTips','or foldCam ~= nil and foldCam.Enabled','            or (plane and plane:GetAttribute("FoldFinish")=="toybox_stuffing_burst" and not plane:GetAttribute("FoldVisualDone"))')
    # Center the burst while looking slightly down. Use the existing camera's wall clearance.
    after('ChaseCamera','\t\tlocal distance, height = DISTANCE, HEIGHT','''        local burst=remains and plane:GetAttribute("FoldVisualStart")
        if burst then
            local travel=math.clamp((os.clock()-burst-.08)/.78,0,1)
            distance,height=24+10*travel,3+9*travel
        end''')
    after('ChaseCamera','\t\tcamera.CFrame = CFrame.lookAt(final, focus + look * LOOK_AHEAD, up) * jitter','''        if burst and (final-focus).Magnitude>1 then
            local x=math.clamp((os.clock()-burst)/.2,0,1)
            camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(final,focus,up),x*x*(3-2*x))
        end''')

    after('DevTools','{ "Match", {','''            { "Test Stuffing Burst", function() round("devFoldMe","stuffing") end, studio=true, close=true },''')
    before('RoundRuntime','  elseif action=="devTrialBots" and Run:IsStudio() and game.PlaceId==0 and player:GetAttribute("Dev")==true then','''  elseif action=="devBotBurst" and Run:IsStudio() and game.PlaceId==0 and player:GetAttribute("Dev")==true then
   Root:SetAttribute("StudioBotBurst",Root:GetAttribute("StudioBotBurst")==false)''')
    after('DevTools','{ "Bots", {','''            { function()
                return Root:GetAttribute("StudioBotBurst")==false and "Bot folds: Classic" or "Bot folds: Stuffing Burst"
            end, function() round("devBotBurst") end, studio=true },''')
    # Reuse the real fold-me path and one disposable flying opponent when alone.
    after('RoundRuntime','  elseif action=="devFoldMe" and player:GetAttribute("Dev")==true then','''   local testing=value=="stuffing" and Run:IsStudio() and game.PlaceId==0''')
    before('RoundRuntime','    if me.model:GetAttribute("State")=="DESK" then flight:launch(me) end\n    local deadline=os.clock()+15\n    while me.model:GetAttribute("State")~="FLYING" and os.clock()<deadline do task.wait(0.2) end\n    me.devFold=nil','''    if testing and workspace:GetAttribute("DevNoBots") and not flight.tutorialRoom then
     local id="burst-bot:"..me.id
     if not flight.byId[id] then
      local guest=flight:add(nil,{id=id,name="Button",tier="regular",tally=true})
      if guest then
       task.delay(16,function()
        if flight.byId[id]==guest then
         flight:remove(guest,"vacancy")
         self.bots.brains[id]=nil
        end
       end)
       if guest.model:GetAttribute("State")=="DESK" then flight:launch(guest) end
      end
     end
    end''')
    before('RoundRuntime','    if not bot then return end\n    local weapon;for _,mount in bot.loadout.weapon_mounts or {} do weapon=weapon or mount or nil end','''    if testing and not bot then
     local untilTime=os.clock()+5
     repeat
      task.wait(.12)
      for _,other in pairs(flight.pilots) do
       if other.kind=="bot" and other.model:GetAttribute("State")=="FLYING" and combat:enemy(other,me) then bot=other break end
      end
     until bot or os.clock()>untilTime or me.model:GetAttribute("State")~="FLYING"
    end
    if flight.pilots[player]~=me or me.model:GetAttribute("State")~="FLYING" then return end''')
    change('RoundRuntime','    combat:hit(bot,me,me.model:GetAttribute("Health"),workspace:GetServerTimeNow(),nil,weapon)','''    bot.testBurst=testing
    combat:hit(bot,me,me.model:GetAttribute("Health"),workspace:GetServerTimeNow(),nil,weapon)
    bot.testBurst=nil''')
