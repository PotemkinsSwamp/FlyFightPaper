"""Install the fold presentation in the isolated ThreeMaps composition."""
import json
from pathlib import Path

def artwork(assets,folder,filename):
    """Only include the files used by this effect. No local Studio content paths."""
    if filename=='Mint.luau':
        token,meshes,images='MINT_ASSETS',('Card','Stamp','Foil','Shell'),('Stock','Label','Shine')
    else:
        assert filename=='BlossomBreak.luau'
        token,meshes,images='CRANE_ASSETS',('Bud','Half','Bloom'),('Indigo','Rose')
    ids={k:assets['meshes']['PaperFinishes/'+k] for k in meshes}
    ids.update({k:assets['images']['Folds/'+k+'.png']['id'] for k in images})
    table='{'+','.join(k+'="rbxassetid://'+v+'"' for k,v in ids.items())+'}'
    text=(folder/filename).read_text(encoding='utf8')
    assert text.count(token)==1
    return text.replace(token,table)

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
   if game.PlaceId~=0 or not Run:IsStudio() then return "classic" end
   return actor.testFold or Root:GetAttribute("StudioBotFold") or "toybox_mint_condition"
  end
  if game.PlaceId==0 and Run:IsStudio() and actor.player:GetAttribute("DevAll") then
   local signature=actor.player:GetAttribute("SignatureTrial")
   if signature=="oof" or signature=="soul_snare" or signature=="crystallized" or signature=="moofo" or signature=="pixel_panic" or signature=="dragonfire" or signature=="blossom_break" then return signature end
  end
  if game.PlaceId==0 and Run:IsStudio() and actor.player:GetAttribute("DevAll") and actor.player:GetAttribute("MintTrial") then return "toybox_mint_condition" end
  return passRules.foldEffect(self.profiles:view(actor.player),actor.player:GetAttribute("DevAll"))
 end
 flight.foldFor=combat.foldFor''')
    # Advertise the authoritative equipped ID. A match needs no inventory or combination table.
    after('FlightService',' model:SetAttribute("Skin",p.skin);model:SetAttribute("Trail",p.trail)',''' if self.foldFor and not p.practice and not self.tutorialRoom then
  p.foldAccount=p.player and p.player:GetAttribute("DevAll")
  model:SetAttribute("FoldEquipped",self.foldFor(p))
 end''')
    before('CombatService',' if self.onDeath then self.onDeath(p,cause,killer,assists,info and info.history or {},damage,total,finisher,far) end',''' local effect="classic"
 if self.foldFor and not p.practice and not self.flight.tutorialRoom and cause~="fresh" and cause~="vacancy" and cause~="round_end" and how.kind~="left" then
  local actor=p
  if killer and killer~=p.id then actor=self.flight.byId[killer] end
  effect=self.foldFor(actor)
 end
 p.model:SetAttribute("FoldOwner",killer)\n p.model:SetAttribute("FoldFinish",effect)''')
    change('CombatService','{kind="death",victim=p.name,victimId=p.id,','{kind="death",foldEffect=effect,victim=p.name,victimId=p.id,')
    before('FlightService',' p.model:SetAttribute("DeathCause",cause or "collision");p.model:SetAttribute("State","DESTROYED");p.model:SetAttribute("Health",0);p.how=how;p.model:SetAttribute("Message",Lines.death(how,"you"))',' p.model:SetAttribute("FoldFinish",nil)')

    change('CombatService','owner=attacker.id,target=target.id,damage=actual,position=position or target.body.Position,weapon=weaponId}',
           'owner=attacker.id,target=target.id,foldEffect=target.model:GetAttribute("FoldFinish"),damage=actual,position=position or target.body.Position,weapon=weaponId}')
    change('CombatEffects','if not PlushFill.burst(event.target','if (not event.foldEffect or event.foldEffect=="classic") and not PlushFill.burst(event.target')
    # Account changes in Studio can also happen while the plane stays in the room.
    after('FlightService','function Service:step(dt)',''' if self.foldFor and not self.tutorialRoom then
  self.nextFoldCheck=(self.nextFoldCheck or 0)-dt
  if self.nextFoldCheck<=0 then
   self.nextFoldCheck=.5
   for _,actor in pairs(self.pilots) do
    if actor.player and not actor.practice and actor.kind=="human" and actor.player:GetAttribute("DevAll")~=actor.foldAccount then
     actor.foldAccount=actor.player:GetAttribute("DevAll")
     actor.model:SetAttribute("FoldEquipped",self.foldFor(actor))
    end
   end
  end
 end''')
    src=(folder/'StuffingBurst.luau').read_text()
    src=src.replace('BUTTON_MESH','rbxassetid://'+assets['meshes']['LooseThreads/Button'])
    src=src.replace('BUTTON_FINISHES',','.join('"rbxassetid://'+assets['images'][f'LooseThreads/Polish{i}.png']['id']+'"' for i in range(1,4)))
    # Cotton is shared by damage on the Plush skin and the selected finisher.
    before('PlaneDeaths','function Stuffing.isPlush(model)','function Stuffing.tuft() return template end')
    change('PlaneDeaths','task.spawn(function()\n    local ok,made=pcall(function()', '''local loading,wanted=false,false
function Stuffing.need(on)
    wanted=on
    if not on then
        if template then template:Destroy() template=nil end
        if #active==0 and #spare>0 then
            for _,p in spare do p:Destroy() end
            table.clear(spare)
        end
        return
    end
    if template or loading then return end
    loading=true
    task.spawn(function()
    local ok,made=pcall(function()''')
    before('PlaneDeaths','    if ok and made then\n        made.TextureID=', '''    loading=false
    if not wanted then
        if ok and made then made:Destroy() end
        return
    end''')
    change('PlaneDeaths','end)\nreturn Stuffing','    end)\nend\nreturn Stuffing')
    registry=(folder/'FoldEffects.luau').read_text()
    mint=artwork(assets,folder,'Mint.luau')
    registry=registry.replace('MINT_WIDTHS',(folder/'mint/widths.json').read_text())
    registry=registry.replace('MINT_HEIGHTS',(folder/'mint/heights.json').read_text())
    factories=[]
    for key,body in [('stuffing_burst',src), ('jack_in_the_box',(folder/'Jack.luau').read_text()), ('mint_condition',mint)]:
        factories.append('factories.toybox_'+key+'=function(props)\n'+body+'\nend')
    factories.append('factories.oof=function(props)\n'+(folder/'Oof.luau').read_text()+'\nend')
    factories.append('factories.soul_snare=function(props)\n'+(folder/'SoulSnare.luau').read_text()+'\nend')
    factories.append('factories.crystallized=function(props)\n'+(folder/'Crystallized.luau').read_text().replace('JET_SURFACE',(folder/'crystal-surface.json').read_text())+'\nend')
    factories.append('factories.moofo=function(props)\n'+(folder/'MooFO.luau').read_text()+'\nend')
    factories.append('factories.pixel_panic=function(props)\n'+(folder/'PixelPanic.luau').read_text()+'\nend')
    factories.append('factories.blossom_break=function(props)\n'+artwork(assets,folder,'BlossomBreak.luau')+'\nend')
    factories.append('factories.dragonfire=function(props)\n'+(folder/'Dragon.luau').read_text()+'\nend')
    registry=registry.replace('-- REGISTER_EFFECTS','\n'.join(factories))
    # Let the new presentation use the existing rider's spherecast and bounce.
    before('PlaneDeaths','local function breakApart(model, parts, velocity)','local roll')
    change('PlaneDeaths','local function roll(from, delta, radius)','roll=function(from, delta, radius)')
    # The signature cues the official sound exactly at breakup, including on solo crashes.
    change('Audio','if folded and folded:GetAttribute("Skin")=="noob_blade" then Audio.play("oof",event.position) end',
           'if event.foldEffect~="oof" and folded and folded:GetAttribute("Skin")=="noob_blade" then Audio.play("oof",event.position) end')
    change('PlaneDeaths','local function pieces(model)','local function pieces(model,keep)')
    change('PlaneDeaths','and not part:GetAttribute("SkinHidden") then -- under a shape skin',
           'and not part:GetAttribute("SkinHidden") and (not keep or keep(part)) then -- under a shape skin')
    before('PlaneDeaths','local function play(model, cause)','local Folds=(function()\n'+registry+'\nend)()')
    before('PlaneDeaths','\tlocal parts, rider = pieces(model), {}','    if Folds.play(model,centreOf(model)) then return end')
    # Only arrest the local flight until the server confirms credit. Never show two finishes.
    change('PlaneDeaths','\tplay(model, "collision")','\tstarted[model]=os.clock()')
    after('PlaneDeaths','\tlocal balls, sums = {}, {}','    Folds.step(now)')
    change('PlaneDeaths','\t\t\tif model:GetAttribute("State") == "DESTROYED" and not started[model] and model.Parent == planes then play(model, model:GetAttribute("DeathCause")) end','''            if model:GetAttribute("State")~="DESTROYED" or model.Parent~=planes then return end
            predicted[model]=nil
            local deadline=os.clock()+.18
            while not model:GetAttribute("FoldFinish") and os.clock()<deadline and model.Parent==planes do
                RunService.Heartbeat:Wait()
            end
            if model.Parent==planes and model:GetAttribute("State")=="DESTROYED" then
                play(model,model:GetAttribute("DeathCause"))
            end''')
    # Time from first visible frame, not server timestamp. Keep the original camera clock for classic.
    change('FoldCam','function FoldCam.show(folder, who, mine, weapon)','function FoldCam.show(folder, who, mine, weapon, effect)')
    change('FoldCam','shot = { folder = folder, who = who, mine = mine, weapon = weapon, began =','shot = { effect = effect, folder = folder, who = who, mine = mine, weapon = weapon, began =')
    change('FoldCam','mine, event.how and event.how.weapon)','mine, event.how and event.how.weapon, event.foldEffect)')
    change('FoldCam','if t < WAIT then return end','''if not shot.delay then
            if mine and shot.effect and shot.effect~="classic" then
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
    after('MatchTips','or foldCam ~= nil and foldCam.Enabled','            or (plane and plane:GetAttribute("FoldVisualStart") and not plane:GetAttribute("FoldVisualDone"))')
    # Keep the costume clear of the death slip, gauges and small-screen standings hint.
    after('FlightHUD','\t\tlocal watching=foldCam~=nil and foldCam.Enabled','''        if shown and (plane:GetAttribute("FoldFinish")=="oof" or plane:GetAttribute("FoldFinish")=="soul_snare" or plane:GetAttribute("FoldFinish")=="crystallized" or plane:GetAttribute("FoldFinish")=="moofo" or plane:GetAttribute("FoldFinish")=="pixel_panic" or plane:GetAttribute("FoldFinish")=="blossom_break" or plane:GetAttribute("FoldFinish")=="dragonfire" or plane:GetAttribute("FoldFinish")=="toybox_jack_in_the_box" or plane:GetAttribute("FoldFinish")=="toybox_mint_condition") and plane:GetAttribute("FoldVisualStart") and not plane:GetAttribute("FoldVisualDone") then
            watching=true
        end''')
    # Center the burst while looking slightly down. Use the existing camera's wall clearance.
    after('ChaseCamera','\t\tlocal distance, height = DISTANCE, HEIGHT','''        local burst=remains and plane:GetAttribute("FoldVisualStart")
        if burst then
            local travel=math.clamp((os.clock()-burst-.08)/.78,0,1)
            if plane:GetAttribute("FoldFinish")=="oof" then
                local age=os.clock()-burst
                if flat and flat.Magnitude>.1 then aim=flat.Unit end
                local spread=1-math.exp(-math.max(0,age-.36)*3.5)
                local reduced=Root:GetAttribute("ReducedShake")
                local narrow=math.max(1,1.50*camera.ViewportSize.Y/math.max(camera.ViewportSize.X,1))
                distance=(18+(reduced and 5 or 9)*spread)*narrow
                height=5+6*spread
            elseif plane:GetAttribute("FoldFinish")=="soul_snare" then
                local age=os.clock()-burst
                if flat and flat.Magnitude>.1 then aim=flat.Unit end
                local rise=math.clamp(age/.57,0,1)
                local dive=math.clamp((age-1.49)/.57,0,1)
                local reduced=Root:GetAttribute("ReducedShake")
                local narrow=math.max(1,1.45*camera.ViewportSize.Y/math.max(camera.ViewportSize.X,1))
                distance=(23-(reduced and 2 or 5)*rise+(reduced and 1 or 3)*dive)*narrow
                height=4+8*rise+3*dive
            elseif plane:GetAttribute("FoldFinish")=="crystallized" then
                local age=os.clock()-burst
                local close=math.clamp(age/.67,0,1)
                local back=1-math.exp(-math.max(0,age-1.42)*6.8)
                local reduced=Root:GetAttribute("ReducedShake")
                distance,height=24-(reduced and 2 or 6)*close+(reduced and 6 or 13)*back,4+close*3-back*4
            elseif plane:GetAttribute("FoldFinish")=="moofo" then
                local age=os.clock()-burst
                if flat and flat.Magnitude>.1 then aim=flat.Unit end
                local zoom=math.clamp((age-.85)/1.04,0,1)
                local dart=math.clamp((age-2.14)/.25,0,1)
                distance,height=24-7*zoom+3*dart,4.4-3.6*zoom
            elseif plane:GetAttribute("FoldFinish")=="pixel_panic" then
                local age=os.clock()-burst
                local close=math.clamp(age/.42,0,1)
                local release=1-math.exp(-math.max(0,age-.57)*7)
                local reduced=Root:GetAttribute("ReducedShake")
                distance,height=24-(reduced and 1 or 6)*close+(reduced and 6 or 14)*release,3+close*3-release*4
            elseif plane:GetAttribute("FoldFinish")=="blossom_break" then
                local t=os.clock()-burst
                local close=math.clamp(t/.51,0,1)
                local release=1-math.exp(-math.max(0,t-.69)*6.8)
                local reduced=Root:GetAttribute("ReducedShake")
                distance,height=24-(reduced and 2 or 8)*close+(reduced and 6 or 15)*release,3-close+release*2
            elseif plane:GetAttribute("FoldFinish")=="dragonfire" then
                local t=os.clock()-burst
                local close=math.clamp(t/.46,0,1)
                local release=1-math.exp(-math.max(0,t-.46)*5)
                local reduced=Root:GetAttribute("ReducedShake")
                distance,height=24-(reduced and 1 or 5)*close+(reduced and 5 or 10)*release,3-2*close+4*release
            elseif plane:GetAttribute("FoldFinish")=="toybox_mint_condition" then
                if flat and flat.Magnitude>.1 then aim=flat.Unit end
                local narrow=math.max(1,1.68*camera.ViewportSize.Y/math.max(camera.ViewportSize.X,1))
                local zoom=math.clamp((os.clock()-burst-.24)/.86,0,1)
                distance,height=(23+8*zoom)*narrow,.4
            elseif plane:GetAttribute("FoldFinish")=="toybox_jack_in_the_box" then
                local age=os.clock()-burst
                local wind=math.clamp((age-.49)/.42,0,1)-math.clamp((age-1.46)/.39,0,1)
                local narrow=math.max(1,1.68*camera.ViewportSize.Y/math.max(camera.ViewportSize.X,1))
                distance,height=(22-7.5*wind)*narrow,1-2*wind+4*(1-math.clamp(age/.62,0,1))
            else
                distance,height=24+10*travel,3+9*travel
            end
        end''')
    after('ChaseCamera','\t\tcamera.CFrame = CFrame.lookAt(final, focus + look * LOOK_AHEAD, up) * jitter','''        if burst and (final-focus).Magnitude>1 then
            local x=math.clamp((os.clock()-burst)/.2,0,1)
            camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(final,focus,up),x*x*(3-2*x))
            if not Root:GetAttribute("ReducedShake") then
                local impulse=Deaths.foldKick(plane)
                camera.CFrame*=CFrame.Angles(.077*impulse,.021*impulse,-.039*impulse)
            end
        end''')

    after('ChaseCamera','camera.FieldOfView = fov - (drift < 1 and 4 * math.sin(math.pi * drift) or 0)', '''        local signature=burst and plane:GetAttribute("FoldFinish")
        local impactTime=if signature=="oof" then .36 elseif signature=="soul_snare" then (os.clock()-burst>1.49 and 2.01 or 1.08) elseif signature=="crystallized" then 1.42 elseif signature=="moofo" then (os.clock()-burst>1.8 and 2.14 or .57) elseif signature=="pixel_panic" then .57 elseif signature=="blossom_break" then .69 elseif signature=="dragonfire" then .46 else nil
        if impactTime and not Root:GetAttribute("ReducedShake") then
            local age=os.clock()-burst-impactTime
            local draw=math.clamp(1+age/.39,0,1)*(1-math.clamp(age/.11,0,1))
            local release=age>=0 and math.exp(-age*7) or 0
            camera.FieldOfView=math.clamp(camera.FieldOfView-10*draw+18*release,48,94)
        end
        if burst and plane:GetAttribute("FoldFinish")=="toybox_mint_condition" and not plane:GetAttribute("FoldVisualDone") then
            local zoom=math.clamp((os.clock()-burst-.24)/.86,0,1)
            local narrow=math.max(1,1.68*camera.ViewportSize.Y/math.max(camera.ViewportSize.X,1))
            local dist=math.max(1,(final-focus).Magnitude)
            local fit=math.deg(2*math.atan((14.8-2.3*zoom)*narrow/dist))
            camera.FieldOfView=math.clamp(fit,30,93)
        end''')
    after('DevTools','{ "Looks", {','''            { "Test Oof!", function() round("devFoldMe","oof") end, studio=true, close=true },
            { "Test Soul Snare", function() round("devFoldMe","phantom") end, studio=true, close=true },
            { "Test Crystallized", function() round("devFoldMe","crystal") end, studio=true, close=true },
            { "Test MooFO", function() round("devFoldMe","ufo") end, studio=true, close=true },
            { "Test Pixel Panic", function() round("devFoldMe","pixel") end, studio=true, close=true },
            { "Test Blossom Break", function() round("devFoldMe","crane") end, studio=true, close=true },
            { "Test Dragonfire", function() round("devFoldMe","dragon") end, studio=true, close=true },
            { "Test Mint Condition", function() round("devFoldMe","mint") end, studio=true, close=true },''')
    after('DevTools','{ "Match", {','''            { "Test Mint Condition", function() round("devFoldMe","mint") end, studio=true, close=true },
            { function() return player:GetAttribute("MintTrial") and "My folds: Mint" or "My folds: Equipped" end,
                function() round("devMintTrial") end, studio=true },
            { "Test Jack in the Box", function() round("devFoldMe","jack") end, studio=true, close=true },
            { "Test Stuffing Burst", function() round("devFoldMe","stuffing") end, studio=true, close=true },''')
    before('RoundRuntime','  elseif action=="devTrialBots" and Run:IsStudio() and game.PlaceId==0 and player:GetAttribute("Dev")==true then','''  elseif action=="devMintTrial" and Run:IsStudio() and game.PlaceId==0 and player:GetAttribute("Dev")==true then
   player:SetAttribute("SignatureTrial",nil)
   player:SetAttribute("MintTrial",not player:GetAttribute("MintTrial"))
   local actor=flight.pilots[player]
   if actor and actor.model then actor.model:SetAttribute("FoldEquipped",combat.foldFor(actor)) end
  elseif action=="devBotBurst" and Run:IsStudio() and game.PlaceId==0 and player:GetAttribute("Dev")==true then
   local id=Root:GetAttribute("StudioBotFold") or "toybox_mint_condition"
   Root:SetAttribute("StudioBotFold",if id=="classic" then "dragonfire" elseif id=="dragonfire" then "blossom_break" elseif id=="blossom_break" then "pixel_panic" elseif id=="pixel_panic" then "moofo" elseif id=="moofo" then "crystallized" elseif id=="crystallized" then "soul_snare" elseif id=="soul_snare" then "oof" elseif id=="oof" then "toybox_mint_condition" elseif id=="toybox_mint_condition" then "toybox_jack_in_the_box" elseif id=="toybox_jack_in_the_box" then "toybox_stuffing_burst" else "classic")
   for _,bot in pairs(flight.pilots) do
    if bot.kind=="bot" and not bot.practice then bot.model:SetAttribute("FoldEquipped",combat.foldFor(bot)) end
   end''')
    after('DevTools','{ "Bots", {','''            { function()
                local id=Root:GetAttribute("StudioBotFold")
                return if id=="oof" then "Bot folds: Oof!" elseif id=="soul_snare" then "Bot folds: Soul Snare" elseif id=="crystallized" then "Bot folds: Crystallized" elseif id=="moofo" then "Bot folds: MooFO" elseif id=="pixel_panic" then "Bot folds: Pixel Panic" elseif id=="blossom_break" then "Bot folds: Blossom Break" elseif id=="dragonfire" then "Bot folds: Dragonfire" elseif id=="classic" then "Bot folds: Classic" elseif id=="toybox_stuffing_burst" then "Bot folds: Stuffing Burst" elseif id=="toybox_jack_in_the_box" then "Bot folds: Jack in the Box" else "Bot folds: Mint Condition"
            end, function() round("devBotBurst") end, studio=true },''')
    # Reuse the real fold-me path and one disposable flying opponent when alone.
    after('RoundRuntime','  elseif action=="devFoldMe" and player:GetAttribute("Dev")==true then','''   local testing=(value=="oof" or value=="phantom" or value=="crystal" or value=="ufo" or value=="pixel" or value=="crane" or value=="dragon" or value=="stuffing" or value=="jack" or value=="mint") and Run:IsStudio() and game.PlaceId==0''')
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
    change('RoundRuntime','    combat:hit(bot,me,me.model:GetAttribute("Health"),workspace:GetServerTimeNow(),nil,weapon)','''    bot.testFold=testing and (value=="oof" and "oof" or value=="phantom" and "soul_snare" or value=="crystal" and "crystallized" or value=="ufo" and "moofo" or value=="pixel" and "pixel_panic" or value=="crane" and "blossom_break" or value=="dragon" and "dragonfire" or value=="mint" and "toybox_mint_condition" or value=="jack" and "toybox_jack_in_the_box" or "toybox_stuffing_burst") or nil
    combat:hit(bot,me,me.model:GetAttribute("Health"),workspace:GetServerTimeNow(),nil,weapon)
    bot.testFold=nil''')
