"""Compose only the two staged, local trials. Never write to the open place."""
from pathlib import Path
import xml.etree.ElementTree as ET

HERE=Path(__file__).resolve().parent
assert HERE.parents[2].name=='science-lab'
VAULT=HERE.parents[3]/'update-one'/'Vault'
OUT=VAULT/'trial-room.rbxlx'
import sys
three='--three' in sys.argv
base=ET.parse(VAULT/'lab-only.rbxlx' if three else OUT)
town=ET.parse(VAULT/'trial-classroom.rbxlx')
def name(i): return i.findtext('Properties/string[@name="Name"]')
def get(parent,key,kind=None):
    rows=[i for i in parent.iter('Item') if (not kind or i.get('class')==kind) and name(i)==key]
    assert len(rows)==1,(key,len(rows))
    return rows[0]
def src(node): return node.find('Properties/ProtectedString[@name="Source"]')
def module(key): return src(get(base,key,'ModuleScript'))
def replace(f,a,b):
    assert f.text.count(a)==1,(a,f.text.count(a))
    f.text=f.text.replace(a,b)
def add(parent,label,body=None):
    i=ET.SubElement(parent,'Item',{'class':'ModuleScript' if body is not None else 'Folder',
        'referent':'TWO_'+parent.get('referent')+'_'+label})
    p=ET.SubElement(i,'Properties')
    ET.SubElement(p,'string',name='Name').text=label
    if body is not None: ET.SubElement(p,'ProtectedString',name='Source').text=body
    return i
# This local Studio rehearsal keeps both rooms resident anyway. Streaming
# caused the same interiors to transfer a second time on every flight.
if three:
    base.find('Item[@class="Workspace"]/Properties/bool[@name="StreamingEnabled"]').text="false"
rep=base.find('Item[@class="ReplicatedStorage"]')
trial=get(rep,'Trial','Folder')
assert not any(name(i)=='MapShelf' for i in rep.findall('Item')),'Stage a fresh trial first'
shelf=add(rep,'MapShelf')
current=add(shelf,'Lab')
reserve=add(shelf,'Town')
client=get(base.find('Item[@class="StarterPlayer"]/Item[@class="StarterPlayerScripts"]'),'FlyFightPaper','Folder')
for label in ['Arena','CityRug']:
    add(current,label)
    model=get(town.find('Item[@class="Workspace"]'),label,'Model')
    assert not any(o.get('class') in ('LocalScript','Script','ModuleScript') for o in model.iter('Item'))
    reserve.append(model)

# Do not copy unrelated Toolbox models or code from either Studio session.
refs={o.get('referent') for o in reserve.iter('Item') if o!=reserve}
for i in reserve.iter('Item'):
    if i!=reserve:
        i.set('referent','TOWN_'+i.get('referent'))
        props=i.find('Properties')
        for identifier in props.findall('UniqueId'):
            props.remove(identifier)
for field in reserve.iter('Ref'):
    if field.text in refs: field.text='TOWN_'+field.text
    elif field.text!='null': field.text='null'
shared=base.find('SharedStrings')
known={i.get('md5') for i in shared}
for entry in town.find('SharedStrings'):
    if entry.get('md5') not in known: shared.append(entry)
for label,doc in [('TownSettings',town),('LabSettings',base)]:
    body=src(get(doc,'Gameplay','ModuleScript')).text
    add(trial,label,body.replace('script.Parent.JSONTypes','script.Parent.Parent.Generated.JSONTypes'))
for label in ('MapSettings','MapRotation','RoomBallot','RoomCurtain','FlightWindow'):
    add(client if label=='RoomCurtain' else trial,label,(HERE/(label+'.luau')).read_text('utf8'))
boot=src(get(base,'Bootstrap','Script'))
assert 'game.PlaceId==0' in boot.text
replace(boot,'rounds.onBegin=function()',"""require(root.Trial.MapRotation).attach(rounds,function()
 props:reset()
 props=require(script.Parent.PropsService).new(flight.room)
end)
rounds.onBegin=function()""")
runtime=module('RoundRuntime')
replace(runtime,' assert(self.engine:startRound(mode or "FFA"))',' mode=self:enterMap(mode or "FFA")\n assert(self.engine:startRound(mode or "FFA"))')
replace(runtime,'if self.engine.phase=="VOTE" then self.rings:update(snapshot.voteTotals or {}) end','''if self.ballot then
  if self.engine.phase=="VOTE" then
   snapshot.rooms=self.ballot
   self.rings:update(snapshot.voteTotals or {})
  elseif self.engine.phase=="COUNTDOWN" then
   snapshot.nextRoom=self.ballot[Root:GetAttribute("DevMode") or snapshot.nextMode]
  end
 end''')
rings=module('VoteRings')
replace(rings,'ring.words.Text = string.format("%d  %s\\n%d %s", table.find(KEYS, ring.mode), NAMES[ring.mode], count,',
    '''local names=require(game.ReplicatedStorage.FlyFightPaper.Trial.RoomBallot).names
        ring.words.Text = string.format("%d  %s\\n%s\\n%d %s", table.find(KEYS, ring.mode), NAMES[ring.mode],names[self.ballot[ring.mode]], count,''')
ui=module('RoundEnd')
replace(ui,'local MODES =','local mapNames=require(Root.Trial.RoomBallot).names\nlocal MODES =')
replace(ui,'330 + (i - 1) * 430, 50, 400, 130','198 + (i - 1) * 514, 24, 496, 217')
replace(ui,'Size = UDim2.fromOffset(400, 170), Position = strips','Size = UDim2.fromOffset(496, 217), Position = strips')
replace(ui,'end, 38)\n\t\tPaperUI.phone(strips', 'end, 43)\n\t\tPaperUI.phone(strips')
replace(ui,'360, 186, 1200, 50, 36','260, 246, 1400, 50, 36')
replace(ui,'UIArt.results.strip[mode[3]]','UIArt.ingame.prizePaper')
replace(ui,'local most = Instance.new("UITextSizeConstraint")\n\t\tmost.MaxTextSize, most.Parent = 50, strips[i].Label','''local btn=strips[i]
        btn.ImageColor3=({Color3.fromRGB(169,218,255),Color3.fromRGB(255,189,194),Color3.fromRGB(169,245,197)})[i]
        btn.Label.Visible=false
        local function line(key,y,h,size)
            local ink=PaperUI.ink(btn,key,"",35,y,426,h,size)
            return ink
        end
        line("ModeName",26,57,48).Text=i.."  "..mode[2]
        line("RoomName",79,61,51)
        line("Count",141,54,42)
        PaperUI.image(btn,"Tape",UIArt.ingame.tapeLabel,131,-13,234,43,-3)
        ''')
replace(ui,'UDim2.fromOffset(110, 236)','UDim2.fromOffset(110, 265)')
replace(ui,'strips[i].Label.Text = string.format("%d  %s\\n%d %s%s", i, mode[2], count,',
    '''local room=mapNames[snap.rooms and snap.rooms[mode[1]]] or ""
                strips[i].RoomName.Text=room
                strips[i].Count.Text = string.format("%d %s%s",count,''')
replace(ui,'"Vote counted! Fly through another ring to change it." or "Fly through a ring to vote, or press 1, 2 or 3. Nothing can hurt you now."',
    '"Vote counted! Choose again to change it." or (PaperUI.isPhone() and "Tap a card or fly through a ring." or "Fly through a ring, click a card or press 1, 2 or 3.")')
hud=module('FlightHUD')
replace(hud,'capture.Visible = control','capture.Visible = control and snapshot.phase=="ACTIVE"')
replace(hud,'left.Visible = not plane:GetAttribute("Pinned")','left.Visible = not votePhase and not plane:GetAttribute("Pinned")')
replace(hud,'status.Visible = message ~= ""','status.Visible = not votePhase and message ~= ""')
replace(module('TouchControls'),'local showing = flying or editing ~= nil','local showing = (flying and not Root:GetAttribute("WinnersMoment") and not Root:GetAttribute("Cutscene")) or editing ~= nil')
dev=module('DevTools')
replace(dev,'local corner = button(gui, "Dev", BROWN)','''local corner = button(gui, "Dev", BROWN)
    local flags=game.ReplicatedStorage.FlyFightPaper
    flags:GetAttributeChangedSignal("WinnersMoment"):Connect(function()
        corner.Visible=not flags:GetAttribute("WinnersMoment")
    end)''')
replace(ui,'Lines.stable("nextRound", snap.matchId and #snap.matchId or 0, modeName(Root:GetAttribute("DevMode") or snap.nextMode)), "Get ready to fight!"',
    'mapNames[snap.nextRoom] or "Next round",modeName(Root:GetAttribute("DevMode") or snap.nextMode)')

replace(runtime,' workspace.Arena:SetAttribute("LabStart",workspace:GetServerTimeNow())',
        ' if workspace:GetAttribute("ActiveMap")=="Lab" then workspace.Arena:SetAttribute("LabStart",workspace:GetServerTimeNow()) end')
replace(runtime,'then lastRound=self.engine.round table.clear(visited) end','then lastRound=self.engine.round markers=routes.new(workspace.Arena) table.clear(visited) end')
flight=module('FlightService')
flight.text='local FlightWindow=require(game.ReplicatedStorage.FlyFightPaper.Trial.FlightWindow)\n'+flight.text
replace(flight,'p.checkAt=p.launchAt;p.checkCFrame=p.body.CFrame','p.checkAt=p.launchAt;FlightWindow.launch(p);p.checkCFrame=p.body.CFrame')
replace(flight,'p.body.AssemblyLinearVelocity,elapsed,cruise*','p.body.AssemblyLinearVelocity,FlightWindow.elapsed(p,now),cruise*')
replace(flight,'p.checkAt=now\n    if allowed then','FlightWindow.checked(p,now,allowed)\n    p.checkAt=now\n    if allowed then')
replace(flight,'if p.model:GetAttribute("State")~="DESTROYED" then self:destroy(p,{kind="left"},cause) end',
    'if cause=="round_end" then self:clearLandingQueue(p) elseif p.model:GetAttribute("State")~="DESTROYED" then self:destroy(p,{kind="left"},cause) end')
replace(flight,'marker:SetAttribute("ReadyAt",0);marker.Parent=pickupFolder',
    'marker:SetAttribute("ReadyAt",0);if Gameplay.world.town_routes.floor_studs>175 and marker.Size.Y==80 then marker:SetAttribute("FlightLane",true) end;marker.Parent=pickupFolder')
a=flight.text.index(' self.boundsCF,self.boundsSize=self.room:GetBoundingBox()')
b=flight.text.index(' self.remote=Instance.new',a)
body=flight.text[a:b].replace('local pickupFolder=Instance.new("Model")','local pickupFolder=workspace:FindFirstChild("SpeedPickups") or Instance.new("Model");pickupFolder:ClearAllChildren()')
flight.text=flight.text[:a]+' self:loadRoom()\n'+flight.text[b:]
replace(flight,'function Service.new()', 'function Service:loadRoom()\n self.trainCars=nil\n'+body+'end\nfunction Service.new()')
cb=src(get(base,'Bootstrap','LocalScript'))
replace(cb,'require(script.Parent.Loading).show()','require(game.ReplicatedStorage.FlyFightPaper.Trial.MapSettings).client()\nrequire(script.Parent.Loading).show()')
replace(cb,'require(script.Parent.RoundEnd).start()','require(script.Parent.RoundEnd).start()\nrequire(script.Parent.RoomCurtain)()')
from presentation import connect
connect(base,trial,module,replace)

replace(module('SpeedPickups'),'folder.ChildAdded:Connect(track)','''folder.ChildAdded:Connect(track)
 folder.ChildRemoved:Connect(function(marker)
  if tokens[marker] then tokens[marker]:Destroy() tokens[marker]=nil end
 end)''')
signs=module('PaperTargets')
replace(signs,'local signs = {}','''local signs = {}
 local function rebuild()
    for _,tilt in signs do tilt:Destroy() end
    table.clear(signs)
    folder:ClearAllChildren()''')
replace(signs,'local myId =','end\n require(Root.Trial.MapSettings).client(rebuild)\n local myId =')
train=module('TrainMotion')
replace(train,'if not Mono.enabled then return end','')
replace(train,'if not parts then','if not Mono.enabled then parts=nil return end\n  if not parts then')
# The town's vent geometry is fixed. Descendants can arrive before the map
# attribute, so derive blade transforms from the town's immutable positions.
for key in ('FanSpin','DuctRules'):
    replace(module(key),'require(Root.Generated.Gameplay).world.ducts','require(Root.Trial.TownSettings).world.ducts')
duct=module('DuctRules')
for fn,off in [('winds()','{}'),('botRuns()','{}'),('wind(position, look)','1')]:
    header='function DuctRules.'+fn
    replace(duct,header,header+'\n if workspace:GetAttribute("ActiveMap")~="Town" then return '+off+' end')
wind=module('FanWind')
replace(wind,'function FanWind.start()','local function show()\n local old=workspace:FindFirstChild("FanWind") if old then old:Destroy() end')
replace(wind,'return FanWind','function FanWind.start() require(Root.Trial.MapSettings).client(show) end\nreturn FanWind')
tally=module('DeskTally')
replace(tally,'local function watch(desk)','local watched={}\n local function watch(desk)\n  if watched[desk] then return end watched[desk]=true')
replace(tally,'carving.Parent = workspace','carving.Parent = desk')
replace(module('TownLines'),'local toys = workspace:WaitForChild("Arena"):WaitForChild("CityToys")','''local parked=game.ReplicatedStorage:WaitForChild("MapShelf").Town.Arena
 local toys=parked:FindFirstChild("CityToys") or workspace.Arena:WaitForChild("CityToys")''')
# Bind each cloud to its own prop, including late joins while the other room is active.
cloud=src(get(town,'ChalkCloud','ModuleScript')).text.replace(':WaitForChild("ChalkEraser", 30)',':WaitForChild("ChalkEraser",86400)')
add(client,'TownCloud',cloud)
module('ChalkCloud').text="""local lab=require(game.ReplicatedStorage.FlyFightPaper.Shared.LabCloud)
local town=require(script.Parent.TownCloud)
return {
 start=function() task.spawn(town.start) task.spawn(lab.start) end,
 blocks=function(a,b)
    if workspace:GetAttribute("ActiveMap")=="Town" then return town.blocks(a,b) end
    return lab.blocks(a,b)
 end
}"""
if three:
    snow=HERE.parent/'snow-day'
    sys.path.insert(0,str(snow))
    from build import add as snowitem
    from warmth import install
    from tape_roll import fit_roll
    from snowman import build as giant
    winter=add(shelf,'Winter')
    add(client,'MapShortcuts',(HERE/'MapShortcuts.luau').read_text('utf8'))
    replace(dev,'list.Parent = gui','list.Parent = gui\n if studio then require(script.Parent.MapShortcuts)(gui,corner,list,button) end')
    replace(runtime,'  elseif action=="endMatch" and player:GetAttribute("Dev")==true then','''  elseif action=="devTravel" and game.PlaceId==0 and Run:IsStudio() and player:GetAttribute("Dev")==true then
   local options=require(Root.Trial.RoomBallot)
   if self.joined[player] and self.engine.phase=="ACTIVE" and not self.flight.tutorialRoom
     and options.names[value] and value~=workspace:GetAttribute("ActiveRoom")
     and not self.quickRoom and os.clock()>=(self.tripReadyAt or 0) then
    self.quickRoom=value
    self.engine:_close(self.engine:_clock(),"map_preview")
   end
  elseif action=="endMatch" and player:GetAttribute("Dev")==true then''')
    replace(runtime,' self.finished=true\n self.lastRound=', ''' self.finished=true
 if self.quickRoom then
  -- Drain the old round normally. No winners, payout or vote for this preview.
  self.flight:hold(true)
  self.engine.phase="COUNTDOWN"
  self.engine.phaseEndsAt=self.engine:_clock()+Config.rounds.launch_countdown_seconds
  self.engine.nextMode=self.engine.round.mode
  self.settled=true
  return
 end
 self.lastRound=''')
    replace(runtime,'snapshot.nextRoom=self.ballot[Root:GetAttribute("DevMode") or snapshot.nextMode]', '''snapshot.nextRoom=self.quickRoom or self.ballot[Root:GetAttribute("DevMode") or snapshot.nextMode]
   self:prepareRoom(snapshot.nextRoom)''')
    replace(runtime,' if self.engine.round and self.engine.round.result then\n  local result=table.clone(snapshot.result)', ''' if self.quickRoom then
  snapshot.result=nil
  snapshot.nextMode=self.engine.round.mode
 elseif self.engine.round and self.engine.round.result then
  local result=table.clone(snapshot.result)''')
    replace(hud,'local voteArrow, votePhase, playing =','local countingDown=false\n\tlocal voteArrow, votePhase, playing =')
    replace(hud,'votePhase, playing = snapshot.phase == "VOTE", snapshot.phase == "ACTIVE"','votePhase, playing = snapshot.phase == "VOTE", snapshot.phase == "ACTIVE"\n\t\tcountingDown = snapshot.phase=="COUNTDOWN"')
    replace(hud,'matchInfo.Enabled=shown','matchInfo.Enabled=shown and not countingDown')
    replace(hud,'local shown=plane~=nil','local shown=not Root:GetAttribute("RoomTrip") and plane~=nil')
    replace(module('TouchControls'),'local showing = (flying and','local showing = (flying and not Root:GetAttribute("RoomTrip") and')
    replace(ui,'show(banner)','show(if snap.nextRoom==workspace:GetAttribute("ActiveRoom") then banner else nil)')
    replace(module("RoomLook"),'local sky = Lighting:FindFirstChildOfClass("Sky")',
            'local sky = script.Parent.Courtyard:FindFirstChildOfClass("Sky") or Lighting:FindFirstChildOfClass("Sky")')
    for name3 in ('Courtyard','WeatherTrip'):
        add(client,name3,(HERE/(name3+'.luau')).read_text('utf8'))
    arena=get(reserve,'Arena','Model')
    city=get(arena,'CityToys')
    fit_roll(arena,city,name)
    giant(arena,city,name)
    model=get(arena,'PondGiant')
    arena.remove(model)
    winter.append(model)
    start=base.find('Item[@class="StarterPlayer"]/Item[@class="StarterPlayerScripts"]')
    target=HERE.parents[2]/'FlightTest'
    snow_script=ET.parse(target/'SnowStudy.rbxmx').find('Item')
    src(snow_script).text=(snow/'SnowStudy.luau').read_text('utf8')
    start.append(snow_script)
    lips=get(ET.parse(target/'SnowDay-FlightTest.rbxlx'),'RoofLips','StringValue')
    trial.append(lips)
    install(base,start,snowitem,name,True)
    add(trial,'WeatherAwards',(HERE/'WeatherAwards.luau').read_text('utf8'))
    replace(flight,' Icefall.step(self,dt,now,Root:GetAttribute("SnowRound"))',
        ' require(Root.Trial.WeatherAwards).step(self,now,dt,Root)\n Icefall.step(self,dt,now,Root:GetAttribute("SnowRound"))')
    from weather_burst import install as weather_burst
    weather_burst(trial,module,cb,add,replace)
    from desk_vote import install as desk_vote
    desk_vote(client,trial,module,add,replace)
    from finishes import apply
    apply(base,[base.find('Item[@class="Workspace"]'),winter,get(trial,'RoomHeater','Model')],name)
    # Reconcile the newer pre-beta after the pinned Update 1 overlays.
    from prebeta import install as add_prebeta
    add_prebeta(base.getroot())
    OUT=target/'ThreeMaps-FlightTest.rbxlx'
    tmp=OUT.with_suffix('.building')
    base.write(tmp,encoding='utf-8')
    if '--stage' not in sys.argv and not OUT.with_suffix('.rbxlx.lock').exists():tmp.replace(OUT)
    print(OUT,'staged' if tmp.exists() else 'ready')
    sys.exit(0)
# Preserve the staged lab as a separate fallback.
tmp=OUT.with_suffix('.building')
base.write(tmp,encoding='utf-8')
backup=VAULT/'lab-only.rbxlx'
import shutil
shutil.copyfile(OUT,backup)
tmp.replace(OUT)
print(OUT,OUT.stat().st_size)
