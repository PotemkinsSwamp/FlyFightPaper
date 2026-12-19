"""Apply First Fold's pinned pre-beta changes after the isolated ThreeMaps build."""
import io
import re
import subprocess
import tarfile
import tempfile
from pathlib import Path
from xml.etree import ElementTree as ET

HERE=Path(__file__).resolve().parent
REPO=Path('D:/FlyFightPaper')
BASE='54dcb1f59cd8bc0bd6bc52b564a2d5c480e5b415'
BETA='255c131579df35339fba5caf4627cd38264f01d7'

def revision(commit):
    raw=subprocess.check_output(['git','-C',str(REPO),'archive',commit,'src'])
    with tarfile.open(fileobj=io.BytesIO(raw)) as tf:
        return {f.name:tf.extractfile(f).read().decode('utf-8-sig').replace('\r','')
                for f in tf if f.name.endswith('.luau')}

def merge(current,old,new):
    if current.strip()==old.strip(): return new
    with tempfile.TemporaryDirectory() as tmp:
        files=[Path(tmp)/f for f in ('trial','base','beta')]
        for p,d in zip(files,[current,old,new]): p.write_bytes(d.encode())
        r=subprocess.run(['git','merge-file','-p','-L','TEST','-L','OLD','-L','BETA',*files],capture_output=True)
        assert 0<=r.returncode<=127,r.stderr
        return r.stdout.decode().replace('\r','')

def one(s,a,b):
    assert s.count(a)==1,(a,s.count(a))
    return s.replace(a,b)

def resolve(name,s):
    """Combine the vault's extensions with changes to the same lines in First Fold."""
    both=lambda t,b:t+b
    test=lambda t,b:t
    beta=lambda t,b:b
    rules={
        'client_Bootstrap':[both],
        'client_ChaseCamera':[
            lambda t,b:b[:b.index('\t\tif not position')]+t[t.index('        local burst'):t.index('\t\tif not position')]+b[b.index('\t\tif not position'):],
            lambda t,b:b+t[t.index('        if burst'):]],
        'client_DailyGiftScreen':[test],
        'client_DevTools':[both],
        'client_FlightHUD':[
            lambda t,b:t.rstrip()+' and not Root:GetAttribute("StandingsOpen")\n',
            lambda t,b:b.replace('action("fresh")','deskAction("fresh")'),
            lambda t,b:t.replace('and not watching --','and not watching and not Root:GetAttribute("StandingsOpen") --'),
            lambda t,b:t.splitlines(True)[0]],
        'client_FoldCam':[lambda t,b:t.splitlines(True)[0]],
        'client_Hangar':[lambda t,b:''.join(t.splitlines(True)[:2])+b,
            lambda t,b:one(b,'local function pick(i)','''local function pick(i)
        if not state.range and not state.classes and Perks.lock(i,player:GetAttribute("Prestige")) then return end'''),beta],
        'client_HangarCustomize':[test,test],
        'client_MatchTips':[lambda t,b:b.replace('or Reactions.overTip()', 'or Reactions.overTip()\n            or (plane and plane:GetAttribute("FoldVisualStart") and not plane:GetAttribute("FoldVisualDone"))')],
        'client_MenuController':[lambda t,b:b.replace('if state.giftAsked~=today','if not game:GetService("RunService"):IsStudio() and state.giftAsked~=today')],
        'client_RoundEnd':[test,lambda t,b:b.split('\t\telseif snap.phase == "VOTE"')[0]+t[t.index('\t\telse'):],test],
        'client_TouchControls':[lambda t,b:b.splitlines(True)[0]+t.splitlines(True)[1]],
        'client_WinnersCutscene':[lambda t,b:t[t.index('local function labLens'):],lambda t,b:t.replace('keptDrawn(true); ','')],
        'server_BotService':[lambda t,b:t[:t.index(' local count')]+b[b.index(' local count'):]],
        'server_CombatService':[
            lambda t,b:b.splitlines(True)[0]+''' local owner=p.how and p.how.shatterOwner
 local credit=rammer or (cause=="weapon" and owner~=p.id and killer~=owner and owner)
 if credit then
  killer,finisher,assists=credit,nil,{}
  for id,amount in pairs(damage) do
   if id~=credit and amount>=p.stats.health*Config.assist_min_fraction_original_health then table.insert(assists,id) end
''',
            lambda t,b:b.splitlines(True)[0]+t[t.index(' local effect'):t.index(' if self.onDeath')]+b[b.index(' local wanted'):].replace('kind="death",victim','kind="death",foldEffect=effect,victim'),
            lambda t,b:b+t[:t.index('   local attacker')].replace('if not breakAt then','if canHitProps and not breakAt then')],
        'server_FlightService':[both],
        'server_HangarService':[test],
        'server_ProfileService':[both,lambda t,b:b.replace('local allowed={','local allowed={trialAlbum=true,trialPass=true,trialFlight=true,trialTitle=true,trialProgress=true,'),
            lambda t,b:t[:t.index(' elseif')]+' elseif op.kind=="dailyGift" and op.claim then\n'],
        'server_RoundRuntime':[
            lambda t,b:t.splitlines(True)[1]+b+'    bot.testFold=nil\n',
            lambda t,b:t[:t.index(' combat.onDamage')]+t[t.index(' local passRules'):t.index(' combat.onDeath')]+b,
            lambda t,b:b.splitlines(True)[0],
            lambda t,b:b.splitlines(True)[0]+t,
            lambda t,b:t.replace('paper=finalPaper*input','paper=wanted+finalPaper*input'),
            lambda t,b:b[:b.index('  self.profileView')]+t],
        'shared_CommerceRules':[lambda t,b:b[:b.index('function Rules.dailyGiftReward')]+t,beta],
        'shared_Missions':[lambda t,b:b[:b.index('function Missions.swapPrice')]+t],
    }
    callbacks=iter(rules.get(name,[]))
    def solve(m):
        fn=next(callbacks,None)
        assert fn,name
        return fn(*m.groups())
    s=re.sub(r'<<<<<<< TEST\n([\s\S]*?)=======\n([\s\S]*?)>>>>>>> BETA\n',solve,s)
    assert not next(callbacks,None) and '<<<<<<<' not in s,name
    return s

def preview_lifetime(s):
    # BinderSide belongs to the redraw. Retire the asynchronous previews
    # before the widget reconciler destroys their parent on the showroom.
    s=one(s,'\tlocal displayed, pending, previewNote -- the last complete plane and the one currently loading',
        """\tlocal displayed, pending, previewNote -- the last complete plane and the one currently loading
	local function releasePreview()
		local current, loading = displayed, pending
		displayed, pending, previewNote = nil, nil, nil
		if loading then loading:Destroy() end
		if current then current:Destroy() end
	end""")
    s=one(s,'\trender = function()\n\t\tui.begin()',
        '\trender = function()\n\t\tif not profile or state.page == "shelf" then releasePreview() end\n\t\tui.begin()')
    start=s.index('\t\t\tif pending then pending:Destroy(); pending = nil end',s.index('local function preview('))
    end=s.index('\t\t\tlocal w = math.min(pw, ph',start)
    s=one(s,"view.ZIndex, view.Name, view.BackgroundTransparency = 2, \"PlanePreview\", 1","view.ZIndex, view.Name, view.BackgroundTransparency = (state.slot==\"skin\" or trailPage or foldID) and 5 or 2, \"PlanePreview\", 1")
    s=one(s,"sheet.ScaleType, sheet.ImageColor3 = Enum.ScaleType.Stretch, Color3.fromRGB(249, 249, 250)","sheet.ZIndex = 5\n\t\t\tsheet.ScaleType, sheet.ImageColor3 = Enum.ScaleType.Stretch, Color3.fromRGB(249, 249, 250)")
    return s[:start]+'\t\t\treleasePreview()\n'+s[end:]


def adapt(name,s):
    # Match actions use the beta's card. The journal and podium keep the album renderer.
    if name in ('client_RoundEnd','client_Scoreboard'):
        s=s.replace('require(script.Parent.PilotCard)','require(script.Parent.RivalCard)')
    if name=='client_FoldCam':
        s=s.replace('local PilotCard = require(script.Parent.PilotCard)','local NameLine = require(script.Parent.NameLine)',1)
        s=one(s,'local PilotCard = require(script.Parent.PilotCard)','local PilotCard = require(script.Parent.RivalCard)\nlocal AlbumCard = require(script.Parent.PilotCard)')
        s=s.replace('PilotCard.pilot(','AlbumCard.pilot(').replace('PilotCard.draw(','AlbumCard.draw(')
    if name=='client_HangarCustomize':
        s=one(s,'{kind=slot,id=worn and "" or chosen}', '{kind=slot,id=worn and "" or chosen,planes={ctx.plane}}')
    if name=='client_HangarStage':
        s=one(s,'if build.locked then locked[i]', '''local gate=not data.classes and not data.range and require(Root.Trial.Ladder).lock(i,game.Players.LocalPlayer:GetAttribute("Prestige"))
            if gate then locked[i]="Prestige "..gate elseif build.locked then locked[i]''')
    if name=='client_Hangar':
        s=preview_lifetime(s)
        s=s.replace('sign = classes and "Skins & trails"','sign = classes and "Looks"')
    if name=='client_MenuController':
        s=one(s,'  local bar=GuiService.TopbarInset',"""  -- The voting line and countdown occupy the top center. Give Menu
  -- its own lane above the debug corner on small or narrow displays.
  local size=gui.AbsoluteSize
  if Root:GetAttribute("DeskBreak") and (PaperUI.isPhone() or size.X<1120) then
   openButton.Position=UDim2.new(0,12+openButton.Size.X.Offset/2,1,-104)
   return
  end
  local bar=GuiService.TopbarInset""")
        s=one(s,' dock();GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(dock)',""" dock();GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(dock)
 Root:GetAttributeChangedSignal("DeskBreak"):Connect(dock)
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(dock)""")
    if name=='client_DeskHangar':
        s=one(s,'for i = 1, 5 do\n\t\t\t\tlocal build = presets','for i = 1, require(Root.Trial.Ladder).totals(player:GetAttribute("Prestige")).slots do\n\t\t\t\tlocal build = presets')
        s=one(s,'local remaining = plane:GetAttribute("ProtectionRemaining")', '''plate.Visible=not Root:GetAttribute("DeskBreak")
        if not plate.Visible then
            repair.Visible=false
            notePaper.Visible=false
            return
        end
        local remaining = plane:GetAttribute("ProtectionRemaining")''')
    if name=='client_WearPicker':
        s=one(s,'local n = #builds','local n = math.min(#builds,require(game.ReplicatedStorage.FlyFightPaper.Trial.Ladder).totals(Players.LocalPlayer:GetAttribute("Prestige")).slots)')
    if name=='client_DailyGiftScreen':
        s=s.replace('if newDay then wasOpen = nil end','')
    if name=='server_ProfileService':
        s=one(s,'Commerce.dailyGiftReward(row)','Commerce.dailyGiftReward(row,p.prestige)')
    if name=='server_RoundRuntime':
        s=one(s,'local p=self.flight:add(player,{loadout=self.flight.selectedLoadout(player),skin=profile.looks.skin,trail=profile.looks.trail})','''local key,skin,trail=self.flight.selectedLooks(player)
    local p=self.flight:add(player,{loadout=self.flight.selectedLoadout(player),skin=skin,trail=trail,lookKey=key})''')
    if name=='server_HangarService':
        s=one(s,'kind~="class" and which>PresetCount','kind~="class" and which>(kind=="loadout" and Perks.totals(profile.prestige).slots or PresetCount)')
    if name=='shared_ProfileSchema':
        s=one(s,'which<=Gameplay.menus.saved_loadouts','which<=(plane=="loadout" and 6 or Gameplay.menus.saved_loadouts)')
        s=s.replace('for i=1,Gameplay.menus.saved_loadouts do p.looks.worn','for i=1,6 do p.looks.worn')
    if name=='client_WearPicker':
        s=one(s,'for i, build in builds do','for i = 1, n do\n        local build=builds[i]')
        s=one(s,'local left = (W - n * CARD', '''local CARD=math.min(CARD,math.floor((W-120-(n-1)*GAP)/n))
    local PHOTO=CARD*PlanePhoto.RATIO
    local left = (W - n * CARD''')
    if name=='client_HangarWalls':
        s=one(s,'if hangars[desk] and hangars[desk].Parent then','if hangars[desk] and hangars[desk]:IsDescendantOf(workspace.Arena) then')
        s=one(s,'function self.update(live, visible)', '''function self.update(live, visible)
        if Root:GetAttribute("RoomTrip") and not visible then
            if not self.swapping then
                self.swapping=true
                table.clear(hangars)
                for hangar,room in rooms do unbuild(room); rooms[hangar]=nil end
                parkedIn=nil
            end
            return
        end
        self.swapping=nil''')
    return s

def key(n):
    return n.findtext('Properties/string[@name="Name"]')

def child(n,k):
    items=[i for i in n.findall('Item') if key(i)==k]
    assert len(items)==1,(key(n),k,len(items))
    return items[0]

def install(root):
    # Only the offline ThreeMaps composition has the shelf and the Update 1 trial.
    def folder(k): return child(root.find('.//Item[@class="'+k+'"]'),'FlyFightPaper')
    rep=folder('ReplicatedStorage')
    trial=child(rep,'Trial')
    child(trial,'MapRotation')
    shelf=child(root.find('Item[@class="ReplicatedStorage"]'),'MapShelf')
    sources={'first':folder('ReplicatedFirst'),'shared':child(rep,'Shared'),'generated':child(rep,'Generated'),
             'client':folder('StarterPlayerScripts'),'server':folder('ServerScriptService')}
    old,new=revision(BASE),revision(BETA)
    # Every patch is relative to the archived release. Only compose it once.
    assert not any(key(i)=='HangarShowroom' for i in sources['client'].findall('Item'))
    changes=0
    for path in sorted(old.keys()|new.keys()):
        if old.get(path)==new.get(path): continue
        _,part,*rest=path.split('/')
        parent=sources[part]
        for k in rest[:-1]: parent=child(parent,k)
        label=rest[-1].split('.')[0]
        name=part+'_'+label
        if name=='client_PilotCard': label='RivalCard'
        if path not in new:
            assert name=='client_BuildShelf'
            parent.remove(child(parent,label))
            changes+=1
            continue
        if path not in old:
            assert not any(key(n)==label for n in parent.findall('Item')),label
            assert not path.endswith(('.client.luau','.server.luau'))
            node=ET.SubElement(parent,'Item',{'class':'ModuleScript','referent':'BETA_'+name})
            props=ET.SubElement(node,'Properties')
            ET.SubElement(props,'string',name='Name').text=label
            field=ET.SubElement(props,'ProtectedString',name='Source')
            text=new[path]
        else:
            field=child(parent,label).find('Properties/ProtectedString[@name="Source"]')
            current=field.text.replace('\r','')
            text=new[path] if name=='client_DeskHangar' else resolve(name,merge(current,old[path],new[path]))
        field.text=adapt(name,text)
        changes+=1
    assert changes==91,changes
    assert 'local mock=Run:IsStudio()' in child(sources['server'],'ProfileRuntime').findtext('Properties/ProtectedString[@name="Source"]')
    assert 'live_sales_authorized"] = true' not in child(sources['generated'],'Commerce').findtext('Properties/ProtectedString[@name="Source"]')
    boards=ET.parse(HERE/'HangarBoards.rbxmx').getroot()
    for item in boards.iter('Item'):
        assert item.get('class') in {'Model','Part','UnionOperation','Folder','Decal','Weld','SpecialMesh'}
        item.set('referent','BOARD_'+item.get('referent'))
    for ref in boards.iter('Ref'):
        if ref.text!='null': ref.text='BOARD_'+ref.text
    bank=root.find('SharedStrings')
    hashes={s.get('md5') for s in bank}
    for entry in boards.findall('SharedStrings/SharedString'):
        if entry.get('md5') not in hashes: bank.append(entry)
    child(rep,'Assets').append(child(boards,'HangarBoards'))
    # Keep the back edge fixed on all 12 player desks. Leave service hangars alone.
    for room in (child(root.find('Item[@class="Workspace"]'),'Arena'),child(child(shelf,'Town'),'Arena')):
        changed=0
        for p in child(room,'CityToys').findall('Item'):
            if key(p)!='desk-hangar': continue
            size=p.find('Properties/Vector3[@name="size"]/Z')
            if float(size.text)!=70: continue
            cf=p.find('Properties/CoordinateFrame[@name="CFrame"]')
            z=cf.find('Z')
            z.text=str(float(z.text)-12.5*float(cf.findtext('R22')))
            size.text='95'
            changed+=1
        assert changed==12,changed
    voice=root.find('Item[@class="VoiceChatService"]')
    if voice is None:
        voice=ET.SubElement(root,'Item',{'class':'VoiceChatService','referent':'BETA_voice'})
        props=ET.SubElement(voice,'Properties')
        ET.SubElement(props,'string',name='Name').text='VoiceChatService'
        ET.SubElement(props,'token',name='UseAudioApi').text='2'
        ET.SubElement(props,'bool',name='EnableDefaultVoice').text='false'
