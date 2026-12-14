"""Compose only the two staged, local trials. Never write to the open place."""
from pathlib import Path
import xml.etree.ElementTree as ET

HERE=Path(__file__).resolve().parent
assert HERE.parents[2].name=='science-lab'
VAULT=HERE.parents[3]/'update-one'/'Vault'
OUT=VAULT/'trial-room.rbxlx'
base=ET.parse(OUT)
town=ET.parse(VAULT/'trial-classroom.rbxlx')
def name(i): return i.findtext('Properties/string[@name="Name"]')
def get(parent,key,kind=None):
    rows=[i for i in parent.iter('Item') if name(i)==key and (not kind or i.get('class')==kind)]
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
for label in ('MapSettings','MapRotation','RoomPicker'):
    add(client if label=='RoomPicker' else trial,label,(HERE/(label+'.luau')).read_text('utf8'))
boot=src(get(base,'Bootstrap','Script'))
assert 'game.PlaceId==0' in boot.text
replace(boot,'rounds.onBegin=function()',"""require(root.Trial.MapRotation).attach(rounds,function()
 props:reset()
 props=require(script.Parent.PropsService).new(flight.room)
end)
rounds.onBegin=function()""")
runtime=module('RoundRuntime')
replace(runtime,'if action=="join" then self:join(player)','if action=="join" then self:join(player,value)')
replace(runtime,'function Runtime:join(player)','function Runtime:join(player,roomChoice)')
replace(runtime,' self.joined[player]=true;player:SetAttribute("InMatch",true)',
        ' if not require(Trial.MapRotation).pick(self,player,roomChoice) then return end\n self.joined[player]=true;player:SetAttribute("InMatch",true)')
replace(runtime,' assert(self.engine:startRound(mode or "FFA"))',' self:enterMap(self.openingMap)\n assert(self.engine:startRound(mode or "FFA"))')
replace(runtime,' workspace.Arena:SetAttribute("LabStart",workspace:GetServerTimeNow())',
        ' if workspace:GetAttribute("ActiveMap")=="Lab" then workspace.Arena:SetAttribute("LabStart",workspace:GetServerTimeNow()) end')
replace(runtime,'then lastRound=self.engine.round table.clear(visited) end','then lastRound=self.engine.round markers=routes.new(workspace.Arena) table.clear(visited) end')
flight=module('FlightService')
replace(flight,'if p.model:GetAttribute("State")~="DESTROYED" then self:destroy(p,{kind="left"},cause) end',
    'if cause=="round_end" then self:clearLandingQueue(p) elseif p.model:GetAttribute("State")~="DESTROYED" then self:destroy(p,{kind="left"},cause) end')
a=flight.text.index(' self.boundsCF,self.boundsSize=self.room:GetBoundingBox()')
b=flight.text.index(' self.remote=Instance.new',a)
body=flight.text[a:b].replace('local pickupFolder=Instance.new("Model")','local pickupFolder=workspace:FindFirstChild("SpeedPickups") or Instance.new("Model");pickupFolder:ClearAllChildren()')
flight.text=flight.text[:a]+' self:loadRoom()\n'+flight.text[b:]
replace(flight,'function Service.new()', 'function Service:loadRoom()\n self.trainCars=nil\n'+body+'end\nfunction Service.new()')
cb=src(get(base,'Bootstrap','LocalScript'))
replace(cb,'require(script.Parent.Loading).show()','require(game.ReplicatedStorage.FlyFightPaper.Trial.MapSettings).client()\nrequire(script.Parent.Loading).show()')
replace(module('MenuController'),'  Loading.town(function()action:FireServer("join")end)\n end',
  '  require(script.Parent.RoomPicker).open(function(key) Loading.town(function()action:FireServer("join",key)end) end)\n end')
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
# Preserve the staged lab as a separate fallback.
tmp=OUT.with_suffix('.building')
base.write(tmp,encoding='utf-8')
backup=VAULT/'lab-only.rbxlx'
import shutil
shutil.copyfile(OUT,backup)
tmp.replace(OUT)
print(OUT,OUT.stat().st_size)
